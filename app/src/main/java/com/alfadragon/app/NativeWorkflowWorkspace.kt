package com.alfadragon.app

import android.view.SoundEffectConstants
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.platform.LocalContext
import androidx.compose.foundation.clickable
import androidx.compose.ui.Alignment
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Brush
import androidx.compose.foundation.lazy.grid.items
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.border
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.material3.Card
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.runtime.Composable
import androidx.compose.runtime.MutableState
import kotlinx.coroutines.delay
import androidx.lifecycle.compose.LocalLifecycleOwner
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.Lifecycle
import androidx.compose.runtime.snapshots.SnapshotStateMap
import androidx.compose.runtime.snapshotFlow
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import org.json.JSONArray
import org.json.JSONObject
import kotlinx.coroutines.launch

@Composable
internal fun Modifier.nativePressFeedback(): Modifier {
    val view = LocalView.current
    var pressed by remember { mutableStateOf(false) }
    val scale by animateFloatAsState(
        targetValue = if (pressed) 0.965f else 1f,
        animationSpec = tween(durationMillis = 90),
        label = "nativePressFeedbackScale"
    )
    return this.graphicsLayer(scaleX = scale, scaleY = scale).pointerInput(view) {
        awaitEachGesture {
            awaitFirstDown(requireUnconsumed = false)
            pressed = true
            var completed = false
            try {
                do {
                    val event = awaitPointerEvent()
                } while (event.changes.any { it.pressed })
                completed = true
            } finally {
                pressed = false
            }
            if (completed) view.playSoundEffect(SoundEffectConstants.CLICK)
        }
    }
}

private val LocalWorkflowDraftStore = staticCompositionLocalOf<SecureSessionStore?> { null }
private val LocalWorkflowDraftUserId = staticCompositionLocalOf { "" }

@Composable
private fun nativeWorkflowDraftExists(formKey: String): Boolean {
    val store = LocalWorkflowDraftStore.current
    val userId = LocalWorkflowDraftUserId.current
    return remember(store, userId, formKey) {
        store != null && userId.isNotBlank() && store.hasNativeDraft(userId, "$formKey:")
    }
}

@Composable
private fun rememberNativeWorkflowDraftStage(formKey: String, hasDraft: Boolean): MutableState<Int> {
    val store = LocalWorkflowDraftStore.current
    val userId = LocalWorkflowDraftUserId.current
    val stage = remember(store, userId, formKey) { mutableStateOf(0) }
    LaunchedEffect(store, userId, formKey) {
        if (store != null && userId.isNotBlank()) {
            var firstEmission = true
            snapshotFlow { stage.value }.collect { value ->
                if (firstEmission) {
                    firstEmission = false
                    return@collect
                }
                delay(180)
                if (stage.value == value && value > 0) {
                    store.setNativeDraft(userId, "$formKey:stage", value.toString())
                    store.setNativeDraft(userId, "$formKey:_touched", "true")
                }
            }
        }
    }
    val lifecycleOwner = LocalLifecycleOwner.current
    DisposableEffect(lifecycleOwner, store, userId, formKey) {
        val observer = LifecycleEventObserver { _, event ->
            if (event == Lifecycle.Event.ON_STOP && store != null && userId.isNotBlank() && stage.value > 0) {
                store.setNativeDraft(userId, "$formKey:stage", stage.value.toString())
                store.setNativeDraft(userId, "$formKey:_touched", "true")
            }
        }
        lifecycleOwner.lifecycle.addObserver(observer)
        onDispose { lifecycleOwner.lifecycle.removeObserver(observer) }
    }
    return stage
}

@Composable
private fun NativeWorkflowDraftResumeButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-1", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), 
    formKey: String,
    hasDraft: Boolean,
    onResume: (Int) -> Unit
) {
    val store = LocalWorkflowDraftStore.current
    val userId = LocalWorkflowDraftUserId.current
    if (hasDraft && store != null && userId.isNotBlank()) {
        TextButton(onClick = {
            val savedStage = store.nativeDraft(userId, "$formKey:stage")?.toIntOrNull()?.coerceIn(1, 2) ?: 1
            onResume(savedStage)
        }, modifier = Modifier.fillMaxWidth()) {
            Text("ادامه پیش‌نویس ذخیره‌شده")
        }
    }
}

@Composable
private fun rememberNativeWorkflowDraftValues(formKey: String): SnapshotStateMap<String, String> {
    val store = LocalWorkflowDraftStore.current
    val userId = LocalWorkflowDraftUserId.current
    val values = remember(store, userId, formKey) {
        val raw = if (store != null && userId.isNotBlank()) store.nativeDraft(userId, "$formKey:values") else null
        val restored = runCatching { JSONObject(raw ?: "{}") }.getOrElse { JSONObject() }
        mutableStateMapOf<String, String>().apply {
            val iterator = restored.keys()
            while (iterator.hasNext()) {
                val key = iterator.next()
                put(key, restored.optString(key))
            }
        }
    }
    fun serialize(): String = JSONObject().apply {
        values.forEach { (key, value) -> put(key, value) }
    }.toString()
    LaunchedEffect(store, userId, formKey) {
        if (store != null && userId.isNotBlank()) {
            var firstEmission = true
            snapshotFlow { serialize() }.collect { serialized ->
                if (firstEmission) {
                    firstEmission = false
                    return@collect
                }
                delay(180)
                if (serialize() == serialized) {
                    if (values.isEmpty()) {
                        store.clearNativeDrafts(userId, "$formKey:")
                    } else {
                        store.setNativeDraft(userId, "$formKey:values", serialized)
                        store.setNativeDraft(userId, "$formKey:_touched", "true")
                    }
                }
            }
        }
    }
    val lifecycleOwner = LocalLifecycleOwner.current
    DisposableEffect(lifecycleOwner, store, userId, formKey) {
        val observer = LifecycleEventObserver { _, event ->
            if (event == Lifecycle.Event.ON_STOP && store != null && userId.isNotBlank()) {
                val serialized = serialize()
                if (values.isEmpty()) {
                    store.clearNativeDrafts(userId, "$formKey:")
                } else {
                    store.setNativeDraft(userId, "$formKey:values", serialized)
                    store.setNativeDraft(userId, "$formKey:_touched", "true")
                }
            }
        }
        lifecycleOwner.lifecycle.addObserver(observer)
        onDispose { lifecycleOwner.lifecycle.removeObserver(observer) }
    }
    return values
}

@Composable
private fun rememberNativeWorkflowDraftClearer(formKey: String): () -> Unit {
    val store = LocalWorkflowDraftStore.current
    val userId = LocalWorkflowDraftUserId.current
    return remember(store, userId, formKey) {
        {
            if (store != null && userId.isNotBlank()) store.clearNativeDrafts(userId, "$formKey:")
        }
    }
}


private fun nativeJalaliDateOrNull(value: String): java.time.LocalDate? =
    runCatching { JalaliCalendar.toGregorian(value) }.getOrNull()

private fun nativeJalaliDateTimeToInstantOrNull(value: String): java.time.Instant? {
    val raw = value.trim()
    runCatching { return java.time.Instant.parse(raw) }
    val parts = raw.split(Regex("\\s+"), limit = 2)
    if (parts.size != 2) return null
    val normalizedTime = parts[1].replace('۰','0').replace('۱','1').replace('۲','2')
        .replace('۳','3').replace('۴','4').replace('۵','5').replace('۶','6')
        .replace('۷','7').replace('۸','8').replace('۹','9')
        .replace('٠','0').replace('١','1').replace('٢','2').replace('٣','3')
        .replace('٤','4').replace('٥','5').replace('٦','6').replace('٧','7')
        .replace('٨','8').replace('٩','9')
    val timeParts = normalizedTime.split(':')
    if (timeParts.size !in 2..3) return null
    val localTime = runCatching {
        java.time.LocalTime.of(
            timeParts[0].toInt(),
            timeParts[1].toInt(),
            if (timeParts.size == 3) timeParts[2].toInt() else 0
        )
    }.getOrNull() ?: return null
    val date = nativeJalaliDateOrNull(parts[0]) ?: return null
    return java.time.LocalDateTime.of(date, localTime)
        .atZone(java.time.ZoneId.of("Asia/Tehran")).toInstant()
}

private fun nativeTodayJalali(): String =
    JalaliCalendar.fromGregorian(java.time.LocalDate.now(java.time.ZoneId.of("Asia/Tehran")))

internal fun nativeWorkflowStepHint(raw: String): String {
    val value = raw.lowercase()
    return when {
        "جست" in value || "فهرست" in value -> "جست‌وجوی زنده در منبع همین زیرماژول؛ موارد مشابه را پیش از ساخت رکورد تازه بررسی کن."
        "تشخیص مشابه" in value || "تکرار" in value -> "تطبیق شناسه، نام و تماس؛ سابقه قدیمی را بدون تأیید به رکورد جدید متصل نکن."
        "انتخاب مشتری" in value || "انتخاب سازمان" in value || "انتخاب فرصت" in value -> "انتخاب رکورد معتبر و حفظ شناسه مرجع در تمام مراحل بعدی."
        "پروفایل" in value || "ذی‌نفع" in value || "مشخصات" in value -> "تکمیل مشخصات هویتی و تصمیم‌گیر؛ موارد نامعلوم را حدس نزن."
        "ویزیت" in value || "بازدید" in value || "گزارش" in value -> "ثبت گزارش در فرم مالک، اتصال به شناسه مشتری و حفظ تاریخ/محدوده واقعی."
        "نیاز" in value || "مصرف" in value || "مقدار" in value || "تناوب" in value -> "ثبت مقدار، واحد، دوره و منبع؛ مشاهده واقعی را از برآورد جدا کن."
        "قیمت" in value || "نسخه جاری" in value -> "کنترل نسخه معتبر، ارز، واحد و تاریخ اعتبار؛ تاریخچه قیمت حفظ شود."
        "اقلام" in value || "محاسبه" in value || "جمع" in value -> "محاسبه ردیف و جمع کل با واحد/ارز یکسان؛ تخفیف و مالیات را کنترل کن."
        "مسیر" in value || "توقف" in value -> "چیدن ترتیب توقف‌ها و اتصال هر توقف به مشتری واقعی؛ تکرار را هشدار بده."
        "پیگیری" in value || "موعد" in value || "گام بعدی" in value -> "تعیین مسئول، موعد تهران و اقدام قابل سنجش؛ مأموریت و اعلان به همان شناسه متصل شوند."
        "بازه" in value || "فیلتر" in value -> "انتخاب بازه و فیلترهای صریح؛ منبع و زمان خواندن را همراه نتیجه نگه دار."
        "تجمیع" in value || "شاخص" in value || "قیف" in value -> "محاسبه فقط از رکوردهای برگشتی؛ مخرج، واحد و منبع شاخص مشخص باشد."
        "مقایسه" in value || "نرمال" in value -> "یکسان‌سازی بازه، واحد و ارز پیش از مقایسه؛ داده ناکافی رتبه‌بندی نشود."
        "جزئیات رکورد" in value || "drill" in value -> "رفتن از نتیجه به رکورد واقعی منبع و نمایش شناسه/فیلترهای مؤثر."
        "کامل بودن داده" in value || "کیفیت داده" in value -> "تفکیک داده ناقص، جدول خالی و خطای دسترسی؛ صفر را از نبود داده جدا کن."
        "شواهد" in value || "سند" in value -> "ثبت منبع، مالک، تاریخ و نوع سند؛ اعتبار اثبات‌نشده قطعی نمایش داده نشود."
        "تأمین‌کننده" in value || "ظرفیت" in value || "احراز" in value -> "بررسی هویت، حوزه، ظرفیت، اعتبار مدارک و ریسک وابستگی."
        "استعلام" in value || "پیشنهاد هر تأمین" in value -> "ثبت پیشنهاد واقعی و نرمال‌سازی واحد، ارز، حمل، مالیات و مهلت اعتبار."
        "قرارداد" in value || "تعهدات" in value || "پیشنهاد تجاری" in value -> "اتصال قیمت و شواهد به نسخه پیشنهاد؛ دامنه، تعهد، زمان و استثناها کنترل شود."
        "سلامت" in value || "انرژی" in value || "خواب" in value -> "ثبت فقط داده شخصی ارائه‌شده با واحد و زمان؛ خروجی تشخیصی تولید نکن."
        "تمرین" in value || "عملکرد واقعی" in value || "ریکاوری" in value -> "ثبت عملکرد واقعی و شدت؛ برنامه از اجرا جدا و ریکاوری بررسی شود."
        "درآمد" in value || "هزینه" in value || "بودجه" in value || "جریان نقدی" in value -> "تفکیک درآمد، هزینه و انتقال؛ مازاد فقط از تراکنش‌های ثبت‌شده محاسبه شود."
        "عادت" in value || "استمرار" in value -> "ثبت انجام یا عدم انجام و مانع؛ استمرار فقط از روزهای ثبت‌شده محاسبه شود."
        "یادگیری" in value || "مهارت" in value || "جلسه" in value || "آزمون" in value -> "ثبت مهارت، منبع، زمان و خروجی قابل سنجش؛ پیشرفت بدون شواهد ادعا نشود."
        "روز" in value || "وظیفه" in value || "زمان‌بندی" in value || "اولویت" in value -> "تطبیق تعهدات با ظرفیت روز؛ کار انجام‌نشده خودکار تکمیل نشود."
        "ریسک" in value || "شدت" in value || "هشدار" in value -> "ثبت شدت، دلیل، منبع و مالک؛ هشدار احتمالی از قطعی جدا باشد."
        "پیش‌نمایش" in value || "بازبینی" in value || "مرور" in value -> "مرور کامل داده، ارتباط‌ها و نتیجه؛ خطاها پیش از ثبت اصلاح شوند."
        "تأیید" in value || "نهایی" in value || "ثبت" in value -> "ثبت فقط پس از تأیید صریح؛ سپس همان رکورد و ارتباط‌های وابسته دوباره خوانده شوند."
        "خروجی" in value -> "خروجی فقط از داده واقعی و فیلترشده؛ ردیف خالی یا ساختگی اضافه نکن."
        else -> "اجرای این گام در فرم تخصصی همین زیرماژول؛ داده و شناسه مرجع در تمام انتقال‌ها حفظ شود."
    }
}

@Composable
internal fun NativeHomePortalScreen(
    modules: List<ModuleItem>,
    accessProfile: String,
    userId: String,
    visualPhotoRefresh: Int,
    layoutEditMode: Boolean,
    layoutRevision: Int,
    onPickImage: (kind: String, targetId: String) -> Unit,
    onSelectRoot: (String) -> Unit
) {
    val context = LocalContext.current
    val roots = listOf(
        Triple("taj", "TAJ", "فروش، مشتریان و عملیات میدانی"),
        Triple("alfa", "ALFA", "کسب‌وکار، سازمان‌ها و قراردادها"),
        Triple("growth", "GROWTH", "رشد، اهداف و توسعه فردی"),
        Triple("smart", "SMART", "تحلیل یکپارچه و مرکز فرماندهی")
    ).filter { item ->
        modules.any { it.key == item.first && it.parent == null } &&
            (accessProfile != "taj_operator" || item.first == "taj")
    }

    Column(
        Modifier.fillMaxSize().padding(horizontal = 12.dp, vertical = 10.dp),
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        Row(
            Modifier.fillMaxWidth().padding(vertical = 12.dp),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Column {
                Text("ALFA DRAGON", fontWeight = FontWeight.Black, color = Color(0xFF111111), style = MaterialTheme.typography.headlineSmall)
                Text("مرکز فرماندهی عملیاتی", color = Color(0xFF38525B), style = MaterialTheme.typography.bodySmall)
            }
        }
        LazyVerticalGrid(
            columns = GridCells.Fixed(2),
            modifier = Modifier.weight(1f).fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(12.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            items(roots, key = { it.first }) { item ->
                val interactionOverlay = when (item.first) {
                    "taj" -> Brush.horizontalGradient(listOf(Color(0xFFE5E8ED).copy(alpha = 0.56f), Color(0xFFFFE5A5).copy(alpha = 0.60f), Color(0xFFD7DDE3).copy(alpha = 0.56f)))
                    "alfa" -> Brush.horizontalGradient(listOf(Color(0xFFE7EDF1).copy(alpha = 0.56f), Color(0xFFBDECF8).copy(alpha = 0.58f), Color(0xFFDDE3E8).copy(alpha = 0.56f)))
                    "growth" -> Brush.horizontalGradient(listOf(Color(0xFFE4ECE8).copy(alpha = 0.56f), Color(0xFFBDEEDB).copy(alpha = 0.58f), Color(0xFFDDE4E1).copy(alpha = 0.56f)))
                    else -> Brush.horizontalGradient(listOf(Color(0xFFE5E9EF).copy(alpha = 0.56f), Color(0xFFD4E5F8).copy(alpha = 0.58f), Color(0xFFD9DEE5).copy(alpha = 0.56f)))
                }
                Card(
                    Modifier.then(nativeLayoutModifier(context, "home-${item.first}", layoutRevision, layoutEditMode, defaultHeightDp = 154f)).fillMaxWidth()
                        .then(if (item.first == "taj") Modifier.shadow(11.dp, MaterialTheme.shapes.large, ambientColor = Color(0xFFFF168D), spotColor = Color(0xFFFF7417)) else Modifier)
                        .nativePressFeedback().clickable { onSelectRoot(item.first) }
                ) {
                    Box(Modifier.fillMaxSize()) {
                        NativeArtwork("${item.first}.svg", Modifier.fillMaxSize())
                        NativeDeviceBackgroundImage(userId, "module", item.first, visualPhotoRefresh, alpha = 0.48f)
                        Column(
                            Modifier.fillMaxSize()
                                .background(interactionOverlay)
                                .border(1.dp, LocalNativeFrameColor.current)
                                .then(if (item.first == "taj") Modifier.border(2.dp, Color(0xFFFF168D), MaterialTheme.shapes.large) else Modifier)
                                .padding(14.dp),
                            verticalArrangement = Arrangement.SpaceBetween
                        ) {
                            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                                Text(item.second, color = Color(0xFF111111), fontWeight = FontWeight.Black, style = MaterialTheme.typography.titleLarge)
                                NativeDeviceProfileImage(userId, "module", item.first, visualPhotoRefresh)
                            }
                            Text(item.third, color = Color(0xFF29434D), style = MaterialTheme.typography.bodySmall)
                            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                                Text("ورود به ماژول  ›", color = Color(0xFF167C9D), fontWeight = FontWeight.Bold, style = MaterialTheme.typography.labelMedium)
                                NativeBlackSilverAction("＋ تصویر", onClick = { onPickImage("module", item.first) }, layoutKey = "action-home-${item.first}")
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
internal fun NativeRootPanelScreen(
    rootKey: String,
    modules: List<ModuleItem>,
    userId: String,
    visualPhotoRefresh: Int,
    visualPhotoMessage: String,
    layoutEditMode: Boolean,
    layoutRevision: Int,
    onPickImage: (kind: String, targetId: String) -> Unit,
    onBack: () -> Unit,
    onOpenModule: (ModuleItem) -> Unit
) {
    val context = LocalContext.current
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
    val children = modules.filter { it.parent == rootKey }.sortedBy { it.sortOrder }
    val bannerGradient = when (rootKey) {
        "taj" -> Brush.horizontalGradient(listOf(Color(0xFFE5E8ED).copy(alpha = 0.56f), Color(0xFFFFE5A5).copy(alpha = 0.58f), Color(0xFFD7DDE3).copy(alpha = 0.54f)))
        "growth" -> Brush.horizontalGradient(listOf(Color(0xFFE4ECE8).copy(alpha = 0.56f), Color(0xFFBDEEDB).copy(alpha = 0.58f), Color(0xFFDDE4E1).copy(alpha = 0.54f)))
        "smart" -> Brush.horizontalGradient(listOf(Color(0xFFE5E9EF).copy(alpha = 0.56f), Color(0xFFD4E5F8).copy(alpha = 0.58f), Color(0xFFD9DEE5).copy(alpha = 0.54f)))
        else -> Brush.horizontalGradient(listOf(Color(0xFFE7EDF1).copy(alpha = 0.56f), Color(0xFFBDECF8).copy(alpha = 0.58f), Color(0xFFDDE3E8).copy(alpha = 0.54f)))
    }
    Column(Modifier.fillMaxSize().padding(horizontal = 12.dp, vertical = 8.dp)) {
        Row(
            Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            NativeBlackSilverAction("＋ افزودن تصویر", onClick = { onPickImage("module", rootKey) }, modifier = Modifier, layoutKey = "action-root-image")
            Text(rootTitle, style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Black)
            if (rootKey == "taj") NativeTajGoldAction("← بازگشت", onClick = onBack)
            else TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-3", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-2", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = onBack) { Text("← بازگشت") }
        }
        Card(
            Modifier.fillMaxWidth().padding(top = 6.dp)
                .then(if (rootKey == "taj") Modifier.shadow(10.dp, MaterialTheme.shapes.large, ambientColor = Color(0xFFFF168D), spotColor = Color(0xFFFF7417)) else Modifier)
        ) {
            Box(Modifier.then(nativeLayoutModifier(context, "root-$rootKey", layoutRevision, layoutEditMode, defaultHeightDp = 132f)).fillMaxWidth()) {
                NativeArtwork("$rootKey.svg", Modifier.fillMaxSize())
                NativeDeviceBackgroundImage(userId, "module", rootKey, visualPhotoRefresh, alpha = 0.48f)
                Row(
                    Modifier.fillMaxSize()
                        .background(bannerGradient)
                        .border(1.dp, LocalNativeFrameColor.current)
                        .then(if (rootKey == "taj") Modifier.border(2.dp, Color(0xFFFF168D), MaterialTheme.shapes.large) else Modifier)
                        .padding(14.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column(Modifier.weight(1f)) {
                        Text(description, color = Color(0xFF29434D), style = MaterialTheme.typography.bodySmall)
                        Text("${children.size} زیرماژول فعال", color = Color(0xFF167C9D), fontWeight = FontWeight.Bold, style = MaterialTheme.typography.labelMedium)
                    }
                    NativeDeviceProfileImage(userId, "module", rootKey, visualPhotoRefresh)
                }
            }
        }
        if (visualPhotoMessage.isNotBlank()) Text(visualPhotoMessage, style = MaterialTheme.typography.labelSmall)
        Text("زیرماژول‌ها", modifier = Modifier.padding(vertical = 10.dp), style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
        LazyVerticalGrid(
            columns = GridCells.Fixed(2),
            modifier = Modifier.weight(1f).fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(10.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            items(children, key = { it.key }) { child ->
                Card(
                    Modifier.then(nativeLayoutModifier(context, "submodule-${child.key}", layoutRevision, layoutEditMode, defaultHeightDp = 126f)).fillMaxWidth()
                        .then(if (rootKey == "taj") Modifier.shadow(9.dp, MaterialTheme.shapes.medium, ambientColor = Color(0xFFFF168D), spotColor = Color(0xFFFF7417)) else Modifier)
                        .nativePressFeedback().clickable { onOpenModule(child) }
                ) {
                    Box(Modifier.fillMaxSize()) {
                        NativeArtwork("${child.key.substringAfter(".")}.svg", Modifier.fillMaxSize())
                        NativeDeviceBackgroundImage(userId, "submodule", child.key, visualPhotoRefresh, alpha = 0.48f)
                        Column(
                            Modifier.fillMaxSize()
                                .background(
                                    if (rootKey == "taj") Brush.verticalGradient(listOf(Color(0xFFE4E7EB).copy(alpha = 0.54f), Color(0xFFFFE6B8).copy(alpha = 0.56f), Color(0xFFB8C0C9).copy(alpha = 0.54f)))
                                    else Brush.verticalGradient(listOf(Color.White.copy(alpha = 0.26f), Color(0xFFE7EDF1).copy(alpha = 0.56f)))
                                )
                                .border(1.5.dp, LocalNativeFrameColor.current)
                                .then(if (rootKey == "taj") Modifier.border(2.dp, Color(0xFFFF168D), MaterialTheme.shapes.medium) else Modifier)
                                .padding(12.dp),
                            verticalArrangement = Arrangement.SpaceBetween
                        ) {
                            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                                Text(child.title, color = Color(0xFF111111), fontWeight = FontWeight.Bold, style = MaterialTheme.typography.titleSmall)
                                NativeDeviceProfileImage(userId, "submodule", child.key, visualPhotoRefresh)
                            }
                            Text(child.key.substringAfter("."), color = Color(0xFF38525B), style = MaterialTheme.typography.labelSmall)
                            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                                Text("ورود", color = Color(0xFF167C9D), fontWeight = FontWeight.Bold, style = MaterialTheme.typography.labelMedium)
                                NativeBlackSilverAction("＋ تصویر", onClick = { onPickImage("submodule", child.key) }, modifier = Modifier, layoutKey = "action-submodule-${child.key}")
                            }
                        }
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
    store: SecureSessionStore,
    userId: String,
    organizationId: String?,
    onSaved: () -> Unit,
    onBack: () -> Unit
) {
    var selectedStage by remember(moduleKey, userId, workflow?.optInt("workflow_version", 0)) {
        mutableIntStateOf(store.lastNativeDialogPayload(userId, moduleKey)?.toIntOrNull()?.coerceAtLeast(0) ?: 0)
    }
    LaunchedEffect(selectedStage, moduleKey, userId) {
        if (userId.isNotBlank()) {
            store.setLastNativeDialog(userId, moduleKey, "workflow_stage")
            store.setLastNativeDialogPayload(userId, moduleKey, selectedStage.toString())
        }
    }
    var searchQuery by remember(moduleKey) { mutableStateOf("") }
    val workflowListState = rememberLazyListState()
    val workflowScope = rememberCoroutineScope()
    val workflowBody = workflow?.optJSONObject("workflow") ?: JSONObject()
    val sourceTables = workflow?.optJSONArray("source_tables") ?: JSONArray()
    val policy = workflow?.optString("write_policy", "unknown") ?: "unavailable"
    val operationalContract = workflowBody.optJSONObject("operational_contract") ?: JSONObject()
    val operationalMode = operationalContract.optString("mode")
    val operationalWritePolicy = operationalContract.optString("write_policy")
    val writeTables = operationalContract.optJSONArray("write_tables") ?: JSONArray()
    val hasWriteContract = operationalContract.optString("entry_table").isNotBlank() && writeTables.length() > 0
    val operationalModeBlocksWrites = operationalMode in setOf("read_only", "disabled", "none")
    val operationalPolicyBlocksWrites = operationalWritePolicy in setOf("read_only", "disabled", "none")
    val readOnly = workflow == null || policy != "confirm" || operationalContract.length() == 0 ||
        !hasWriteContract || operationalModeBlocksWrites || operationalPolicyBlocksWrites
    val specialized = workflowBody.optJSONObject("specialized_flow") ?: JSONObject()
    val purpose = specialized.optString("purpose").takeIf { it.isNotBlank() }
    val execution = specialized.optJSONArray("execution_sequence") ?: JSONArray()
    val stages = workflowBody.optJSONArray("stages")?.takeIf { it.length() > 0 } ?: JSONArray().apply {
        for (index in 0 until execution.length()) {
            val label = execution.optString(index)
            if (label.isNotBlank()) put(JSONObject().put("id", "sequence_${index + 1}").put("label", label))
        }
    }
    val required = specialized.optJSONArray("required_source_tables") ?: JSONArray()
    val requiredFailures = (0 until required.length()).map { required.optString(it) }
        .filter { tableErrors.containsKey(it) || !tables.containsKey(it) }

    CompositionLocalProvider(
        LocalWorkflowDraftStore provides store,
        LocalWorkflowDraftUserId provides userId
    ) {
    LazyColumn(
        state = workflowListState,
        modifier = Modifier.fillMaxSize(),
        verticalArrangement = Arrangement.spacedBy(10.dp)
    ) {
        item {
            Column(Modifier.fillMaxWidth()) {
                Text(moduleTitle, style = MaterialTheme.typography.headlineSmall, fontWeight = FontWeight.Bold)
                Text(moduleKey, style = MaterialTheme.typography.labelSmall)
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
        if (policy == "confirm" && readOnly) {
            item {
                Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "workspace-card-1", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                    Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        Text("ثبت نوشتنی در این پنل قفل است", color = MaterialTheme.colorScheme.error, fontWeight = FontWeight.Bold)
                        Text("قرارداد عملیاتی یا سیاست نوشتن سرور صریحاً تأیید نشده یا read_only است. تا دریافت قرارداد معتبر و سازگار، هیچ نوشتنی از Native اجرا نمی‌شود.", style = MaterialTheme.typography.bodySmall)
                    }
                }
            }
        }
        if (stages.length() > 0) {
            item {
                val safeStageIndex = selectedStage.coerceIn(0, stages.length() - 1)
                val current = stages.optJSONObject(safeStageIndex) ?: JSONObject()
                val currentLabel = current.optString("label", current.optString("id", "مرحله گردش‌کار"))
                val sourceIndex = (safeStageIndex * maxOf(1, required.length()) / maxOf(1, stages.length()))
                    .coerceIn(0, maxOf(0, required.length() - 1))
                val stageSources = current.optJSONArray("source_tables") ?: JSONArray().apply {
                    if (required.length() > 0) put(required.optString(sourceIndex))
                    else if (sourceTables.length() > 0) put(sourceTables.optString(sourceIndex.coerceAtMost(sourceTables.length() - 1)))
                }
                val stageInputs = current.optJSONArray("inputs")
                val stageOperations = current.optJSONArray("operations")
                val stageValidation = current.optJSONArray("validation") ?: specialized.optJSONArray("validation_rules")
                val stageOutputs = current.optJSONArray("outputs") ?: specialized.optJSONArray("outputs")
                val sequenceStart = safeStageIndex * execution.length() / maxOf(1, stages.length())
                val sequenceEnd = maxOf(sequenceStart + 1, (safeStageIndex + 1) * execution.length() / maxOf(1, stages.length())).coerceAtMost(execution.length())
                val stepHints = if (execution.length() > 0) (sequenceStart until sequenceEnd).map { nativeWorkflowStepHint(execution.optString(it)) } else listOf(nativeWorkflowStepHint(currentLabel))
                val interaction = specialized.optJSONObject("interaction_contract") ?: JSONObject()
                val handoffs = specialized.optJSONArray("handoff_rules")
                fun valuesOf(array: JSONArray?): String = if (array == null) "" else
                    (0 until array.length()).map { array.optString(it).trim() }
                        .filter { it.isNotBlank() && it != "null" }.joinToString(" • ")
                fun iconFor(label: String): String = when {
                    label.contains("جست") || label.contains("انتخاب") || label.contains("فهرست") -> "⌕"
                    label.contains("مشتری") || label.contains("سازمان") || label.contains("پروفایل") -> "♙"
                    label.contains("ویزیت") || label.contains("بازدید") || label.contains("گزارش") -> "▤"
                    label.contains("قیمت") || label.contains("محصول") || label.contains("استعلام") -> "◇"
                    label.contains("پیگیری") || label.contains("موعد") || label.contains("مأموریت") -> "◷"
                    label.contains("مرور") || label.contains("بازبینی") || label.contains("کنترل") -> "◉"
                    label.contains("تأیید") || label.contains("نهایی") || label.contains("ثبت") -> "✓"
                    else -> "◆"
                }
                Column(
                    Modifier.fillMaxWidth()
                        .border(1.dp, Color(0xFF8CCFE0), MaterialTheme.shapes.large)
                        .background(Color(0xFFF8FCFD), MaterialTheme.shapes.large)
                        .padding(12.dp),
                    verticalArrangement = Arrangement.spacedBy(10.dp)
                ) {
                    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                        Text("▤ گردش‌کار اجرایی اختصاصی", color = Color(0xFF18252B), fontWeight = FontWeight.Bold)
                        Text("مرحله ${safeStageIndex + 1} از ${stages.length()}", color = Color(0xFF52636A), style = MaterialTheme.typography.labelSmall)
                    }
                    Box(Modifier.fillMaxWidth().height(5.dp).background(Color(0xFFDCE8EC), MaterialTheme.shapes.small)) {
                        Box(Modifier.fillMaxWidth((safeStageIndex + 1).toFloat() / stages.length().toFloat())
                            .height(5.dp).background(Color(0xFF9DFFCF), MaterialTheme.shapes.small))
                    }
                    LazyRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        items(stages.length()) { index ->
                            val stage = stages.optJSONObject(index) ?: JSONObject()
                            val label = stage.optString("label", stage.optString("id", "مرحله ${index + 1}"))
                            val selected = safeStageIndex == index
                            Card(
                                Modifier.clickable { selectedStage = index }
                                    .border(1.dp, if (selected) Color(0xFF9DFFCF) else Color(0xFF657D78), MaterialTheme.shapes.medium)
                            ) {
                                Row(
                                    Modifier.background(if (selected) Color(0xFFDDF7EF) else Color(0xFFFFFFFF))
                                        .padding(horizontal = 10.dp, vertical = 9.dp),
                                    verticalAlignment = Alignment.CenterVertically,
                                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                                ) {
                                    Text(iconFor(label), color = Color(0xFFE4C98F), fontWeight = FontWeight.Bold)
                                    Column {
                                        Text("مرحله ${index + 1}", color = Color(0xFF586970), style = MaterialTheme.typography.labelSmall)
                                        Text(label, color = Color(0xFF18252B), style = MaterialTheme.typography.labelMedium, fontWeight = FontWeight.SemiBold)
                                    }
                                }
                            }
                        }
                    }
                    Text(currentLabel, color = Color(0xFF18252B), style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                    if (!current.optString("description").isNullOrBlank()) {
                        Text("هدف: ${current.optString("description")}", color = Color(0xFF33454D), style = MaterialTheme.typography.bodySmall)
                    }
                    val inputText = valuesOf(stageInputs)
                    if (inputText.isNotBlank()) Text("ورودی‌های لازم: $inputText", color = Color(0xFF33454D), style = MaterialTheme.typography.bodySmall)
                    val operationText = valuesOf(stageOperations).ifBlank { currentLabel + "؛ انجام عملیات در فرم تخصصی همین صفحه." }
                    Text("عملیات: $operationText", color = Color(0xFF33454D), style = MaterialTheme.typography.bodySmall)
                    Text("راهنمای اجرای گام: " + stepHints.joinToString(" "), color = Color(0xFF33454D), style = MaterialTheme.typography.bodySmall)
                    val validationText = valuesOf(stageValidation)
                    if (validationText.isNotBlank()) Text("اعتبارسنجی: $validationText", color = Color(0xFF33454D), style = MaterialTheme.typography.bodySmall)
                    val outputText = valuesOf(stageOutputs)
                    if (outputText.isNotBlank()) Text("خروجی مورد انتظار: $outputText", color = Color(0xFF33454D), style = MaterialTheme.typography.bodySmall)
                    val sourceText = valuesOf(stageSources)
                    if (sourceText.isNotBlank()) Text("منبع داده: $sourceText", color = Color(0xFF586970), style = MaterialTheme.typography.labelSmall)
                    val security = interaction.optString("security").ifBlank { "caller JWT + RLS" }
                    val verify = interaction.optString("verify_after_write").ifBlank { "بازخوانی رکورد پس از ثبت" }
                    Text("امنیت: $security • کنترل پس از ثبت: $verify", color = Color(0xFF586970), style = MaterialTheme.typography.labelSmall)
                    val handoffText = valuesOf(handoffs)
                    if (handoffText.isNotBlank()) Text("اتصال به بخش‌های مرتبط: $handoffText", color = Color(0xFF586970), style = MaterialTheme.typography.labelSmall)
                    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-4", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-3", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { selectedStage = (safeStageIndex - 1).coerceAtLeast(0) }, enabled = safeStageIndex > 0) {
                            Text("→ مرحله قبل")
                        }
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-5", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-4", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                            workflowScope.launch {
                                val targetIndex = if (policy == "confirm" && readOnly) 3 else 2
                                val lastIndex = (workflowListState.layoutInfo.totalItemsCount - 1).coerceAtLeast(0)
                                workflowListState.animateScrollToItem(targetIndex.coerceAtMost(lastIndex))
                            }
                        }) { Text("↧ رفتن به عملیات") }
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-6", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-5", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { selectedStage = (safeStageIndex + 1).coerceAtMost(stages.length() - 1) }, enabled = safeStageIndex < stages.length() - 1) {
                            Text("مرحله بعد ←")
                        }
                    }
                    Text(
                        if (current.optString("interaction") == "final_confirmation")
                            "دروازه تأیید نهایی: ثبت فقط از دکمهٔ تأیید فرم و پس از پیش‌نمایش، اعتبارسنجی و بازخوانی انجام می‌شود."
                        else "انتخاب مرحله فقط موقعیت گردش‌کار را تغییر می‌دهد؛ هیچ داده‌ای بدون اقدام فرم، اعتبارسنجی و تأیید نهایی نوشته نمی‌شود.",
                        color = Color(0xFFE0CDA4), style = MaterialTheme.typography.labelSmall
                    )
                }
            }
        }
        if (moduleKey.startsWith("alfa.") || moduleKey.startsWith("growth.")) {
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
            if (moduleKey == "alfa.accounts" && !readOnly && requiredFailures.isEmpty()) {
                item { NativeAlfaAccountsCreateForm(records, api, organizationId, onSaved) }
            }
            if (moduleKey == "alfa.opportunities" && !readOnly && requiredFailures.isEmpty()) {
                item { NativeAlfaOpportunitiesCreateForm(records, tables["alfa_accounts"] ?: JSONArray(), api, organizationId, onSaved) }
            }
            if (moduleKey == "alfa.requirements" && !readOnly && requiredFailures.isEmpty()) {
                item { NativeAlfaRequirementsCreateForm(records, tables["alfa_opportunities"] ?: JSONArray(), api, organizationId, onSaved) }
            }
            if (moduleKey == "alfa.evidence" && !readOnly && requiredFailures.isEmpty()) {
                item { NativeAlfaEvidenceCreateForm(records, tables["alfa_accounts"] ?: JSONArray(), tables["alfa_opportunities"] ?: JSONArray(), api, organizationId, onSaved) }
            }
            if (moduleKey == "alfa.suppliers" && !readOnly && requiredFailures.isEmpty()) {
                item { NativeAlfaSuppliersCreateForm(records, api, organizationId, onSaved) }
            }
            if (moduleKey == "alfa.quotes" && !readOnly && requiredFailures.isEmpty()) {
                item { NativeAlfaQuotesCreateForm(records, tables["alfa_suppliers"] ?: JSONArray(), tables["alfa_opportunities"] ?: JSONArray(), api, organizationId, onSaved) }
            }
            if (moduleKey == "alfa.proposals" && !readOnly && requiredFailures.isEmpty()) {
                item { NativeAlfaProposalsCreateForm(records, tables["alfa_opportunities"] ?: JSONArray(), api, organizationId, onSaved) }
            }
            if (moduleKey == "alfa.followups" && !readOnly && requiredFailures.isEmpty()) {
                item { NativeAlfaFollowupsCreateForm(records, tables["alfa_accounts"] ?: JSONArray(), tables["alfa_opportunities"] ?: JSONArray(), api, organizationId, onSaved) }
            }
            if (moduleKey == "alfa.analytics") {
                item { NativeAlfaAnalyticsPanel(tables, tableErrors) }
            }
            if (moduleKey == "growth.finance" && !readOnly && requiredFailures.isEmpty()) {
                item { NativeGrowthFinanceCreateForm(records, api, organizationId, onSaved) }
            }
            if ((moduleKey == "growth.finance" || moduleKey == "growth.fitness") && !readOnly && requiredFailures.isEmpty()) {
                item { NativeGrowthGoalCreateForm(tables["growth_goals"] ?: JSONArray(), moduleKey.removePrefix("growth."), api, organizationId, onSaved) }
            }
            if (moduleKey == "growth.fitness" && !readOnly && requiredFailures.isEmpty()) {
                item { NativeGrowthFitnessCreateForm(records, api, organizationId, onSaved) }
            }
            if (moduleKey == "growth.habits" && !readOnly && requiredFailures.isEmpty()) {
                item { NativeGrowthHabitsCreateForm(records, api, organizationId, onSaved) }
            }
            if (moduleKey == "growth.habits" && !readOnly && requiredFailures.isEmpty()) {
                item { NativeGrowthHabitLogCreateForm(records, tables["growth_habit_logs"] ?: JSONArray(), api, organizationId, onSaved) }
            }
            if (moduleKey == "growth.health" && !readOnly && requiredFailures.isEmpty()) {
                item { NativeGrowthHealthCreateForm(records, api, organizationId, onSaved) }
            }
            if (moduleKey == "growth.routine" && !readOnly && requiredFailures.isEmpty()) {
                item { NativeGrowthRoutineCreateForm(records, api, organizationId, onSaved) }
            }
            if (moduleKey == "growth.routine" && !readOnly && requiredFailures.isEmpty()) {
                item { NativeGrowthRoutineTaskActions(records, api, onSaved) }
            }
            if (moduleKey == "growth.routine" && !readOnly && requiredFailures.isEmpty()) {
                item { NativeGrowthRoutineDayCreateForm(tables["growth_days"] ?: JSONArray(), api, organizationId, onSaved) }
                item { NativeGrowthRoutineActionCreateForm(tables["growth_actions"] ?: JSONArray(), tables["growth_days"] ?: JSONArray(), api, organizationId, onSaved) }
                item { NativeGrowthRoutineActionCompletion(tables["growth_actions"] ?: JSONArray(), api, onSaved) }
            }
            if (moduleKey == "growth.learning" && !readOnly && requiredFailures.isEmpty()) {
                item { NativeGrowthLearningCreateForm(records, api, organizationId, onSaved) }
            }
            if (moduleKey == "growth.learning" && !readOnly && requiredFailures.isEmpty()) {
                item { NativeGrowthLearningStepActions(tables["growth_learning_mission_steps"] ?: JSONArray(), api, onSaved) }
            }
            if (moduleKey == "growth.learning" && !readOnly && requiredFailures.isEmpty()) {
                item { NativeGrowthLearningSessionCreateForm(tables["growth_learning_sessions"] ?: JSONArray(), api, organizationId, onSaved) }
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
                NativeDomainRecordCard(moduleKey = moduleKey, record = record, table = primaryTable, api = api, onSaved = onSaved)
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
                Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "workspace-card-2", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                    Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        Text(table, fontWeight = FontWeight.SemiBold)
                        if (failure != null) {
                            Text("خطای خواندن: $failure", color = MaterialTheme.colorScheme.error, style = MaterialTheme.typography.bodySmall)
                        } else {
                            Text("${rows.length()} رکورد واقعی", style = MaterialTheme.typography.bodySmall)
                            for (index in 0 until minOf(rows.length(), 4)) {
                                val row = rows.optJSONObject(index) ?: continue
                                val summary = listOf("account_name", "title", "cafe_name_snapshot", "stage", "status", "growth_date", "mission_date", "issue_date", "id")
                                    .firstNotNullOfOrNull { key -> row.optString(key).takeIf { it.isNotBlank() && it != "null" }?.let { nativeDisplayWorkflowValue(key, it) } }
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
        val hasNativeWriteFlow = moduleKey in setOf(
            "alfa.accounts", "alfa.opportunities", "alfa.requirements", "alfa.evidence",
            "alfa.suppliers", "alfa.quotes", "alfa.proposals", "alfa.followups",
            "growth.finance", "growth.fitness", "growth.habits", "growth.health",
            "growth.learning", "growth.routine"
        )
        if (readOnly || !hasNativeWriteFlow || requiredFailures.isNotEmpty()) {
            item {
                Card {
                    Column(Modifier.padding(12.dp)) {
                        Text("حالت امن خواندن", fontWeight = FontWeight.SemiBold)
                        Text(
                            "قرارداد نوشتن سرور تأیید نشده، فرم تخصصی آماده نیست یا منبع ضروری در دسترس نیست. تا رفع مانع، هیچ عملیات نوشتنی اجرا نمی‌شود.",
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
                Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "workspace-card-3", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                    Column(Modifier.padding(12.dp)) {
                        Text(table, fontWeight = FontWeight.SemiBold)
                        if (failure != null) {
                            Text("خطای خواندن: $failure", color = MaterialTheme.colorScheme.error, style = MaterialTheme.typography.bodySmall)
                        } else {
                            Text("${rows.length()} رکورد قابل مشاهده با نشست فعلی", style = MaterialTheme.typography.bodySmall)
                            for (rowIndex in 0 until minOf(rows.length(), 8)) {
                                val row = rows.optJSONObject(rowIndex) ?: continue
                                val summary = listOf("title", "name", "skill", "topic", "growth_date", "session_date", "scheduled_at", "jalali_date", "account_name", "cafe_name_snapshot", "full_name", "status", "stage", "id")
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
}

@Composable
private fun NativeAlfaAccountsCreateForm(records: JSONArray, api: ApiClient, organizationId: String?, onSaved: () -> Unit) {
    val draftFormKey = "native-workflow:alfa-accounts"
    val clearDraft = rememberNativeWorkflowDraftClearer(draftFormKey)
    val values = rememberNativeWorkflowDraftValues(draftFormKey)
    val scope = rememberCoroutineScope()
    val hasDraft = nativeWorkflowDraftExists(draftFormKey)
    var stage by rememberNativeWorkflowDraftStage(draftFormKey, hasDraft)
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    val keys = listOf("account_name", "national_id", "website", "province", "city", "address", "industry", "primary_contact_name", "primary_contact_role", "primary_contact_phone", "primary_contact_email", "source_url", "source_notes", "estimated_monthly_consumption_kg", "estimated_monthly_spend", "priority_score", "next_action_at", "notes")
    val labels = listOf("نام سازمان", "شناسه ملی", "وب‌سایت", "استان", "شهر", "نشانی", "حوزه فعالیت", "نام مخاطب", "سمت مخاطب", "تلفن", "ایمیل", "منبع", "یادداشت منبع", "مصرف ماهانه (کیلوگرم)", "هزینه ماهانه", "امتیاز اولویت (۰ تا ۱۰۰)", "موعد اقدام بعدی (شمسی YYYY/MM/DD HH:mm، تهران)", "یادداشت پرونده")
    val name = values["account_name"].orEmpty().trim()
    val nationalId = values["national_id"].orEmpty().trim()
    val numericValid = listOf("estimated_monthly_consumption_kg", "estimated_monthly_spend").all { key ->
        values[key].isNullOrBlank() || values[key]?.toDoubleOrNull()?.let { it >= 0 } == true
    }
    val priorityValid = values["priority_score"].isNullOrBlank() || values["priority_score"]?.toIntOrNull()?.let { it in 0..100 } == true
    val nextActionAt = values["next_action_at"].orEmpty().trim()
    val nextActionValid = nextActionAt.isBlank() || nativeJalaliDateTimeToInstantOrNull(nextActionAt) != null
    val duplicate = (0 until records.length()).mapNotNull { records.optJSONObject(it) }.firstOrNull {
        (name.isNotBlank() && it.optString("account_name").equals(name, true)) ||
            (nationalId.isNotBlank() && it.optString("national_id") == nationalId) ||
            (values["website"].orEmpty().isNotBlank() && it.optString("website").equals(values["website"], true))
    }
    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "workspace-card-4", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("ایجاد پرونده سازمان", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            if (stage == 0) {
                NativeWorkflowDraftResumeButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-7", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), draftFormKey, hasDraft) { stage = it }
                Text("پرونده‌های موجود: " + records.length())
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-8", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-6", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    values.clear(); clearDraft()
                    values["account_type"] = "organization"
                    values["contact_status"] = "uncontacted"
                    values["priority_score"] = "0"
                    stage = 1
                }) { Text("＋ پرونده جدید") }
            } else if (stage == 1) {
                Text("نوع حساب", fontWeight = FontWeight.SemiBold)
                LazyRow(horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                    items(listOf("organization", "contractor", "distributor", "hotel_group", "catering", "government", "private_company", "other")) { option ->
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-9", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-7", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values["account_type"] = option }) {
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
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-10", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-8", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values["contact_status"] = option }) {
                            Text(if (values["contact_status"] == option) "✓ " + option else option)
                        }
                    }
                }
                if (duplicate != null) Text("رکورد مشابه: " + duplicate.optString("account_name"), color = MaterialTheme.colorScheme.error)
                if (organizationId.isNullOrBlank()) Text("شناسه سازمان در نشست موجود نیست.", color = MaterialTheme.colorScheme.error)
                if (!nextActionValid) Text("موعد اقدام را به شکل شمسی YYYY/MM/DD HH:mm به وقت تهران وارد کنید.", color = MaterialTheme.colorScheme.error)
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-11", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-9", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 0 }) { Text("انصراف") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-12", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-10", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 2 }, enabled = name.length >= 2 && duplicate == null && !organizationId.isNullOrBlank() && numericValid && priorityValid && nextActionValid) { Text("پیش‌نمایش") }
                }
            } else {
                Text("پیش‌نمایش نهایی")
                Text("نام سازمان: " + name)
                keys.forEachIndexed { index, key -> values[key]?.takeIf { it.isNotBlank() }?.let { Text(labels[index] + ": " + it) } }
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-13", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-11", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 1 }, enabled = !busy) { Text("اصلاح") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-14", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-12", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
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
                                    "next_action_at" -> nativeJalaliDateTimeToInstantOrNull(value)?.let { payload.put(key, it.toString()) }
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
                                if ((0 until rows.length()).none { rows.optJSONObject(it)?.let { row -> row.optString("id") == id && row.optString("organization_id") == organizationId } == true }) throw IllegalStateException("بازخوانی پرونده و سازمان مالک آن تأیید نشد.")
                                values.clear(); clearDraft()
                                stage = 0
                                onSaved()
                            } catch (e: Exception) { error = e.message ?: "ثبت ناموفق بود." }
                            finally { busy = false }
                        }
                    }, enabled = !busy && duplicate == null && !organizationId.isNullOrBlank() && numericValid && priorityValid && nextActionValid) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی و ثبت") }
                }
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        }
    }
}

@Composable
private fun NativeAlfaOpportunitiesCreateForm(
    records: JSONArray,
    accounts: JSONArray,
    api: ApiClient,
    organizationId: String?,
    onSaved: () -> Unit
) {
    val draftFormKey = "native-workflow:alfa-opportunities"
    val clearDraft = rememberNativeWorkflowDraftClearer(draftFormKey)
    val values = rememberNativeWorkflowDraftValues(draftFormKey)
    val scope = rememberCoroutineScope()
    val hasDraft = nativeWorkflowDraftExists(draftFormKey)
    var stage by rememberNativeWorkflowDraftStage(draftFormKey, hasDraft)
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    var accountQuery by remember { mutableStateOf("") }
    var selectedAccountId by remember(draftFormKey) { mutableStateOf(values["account_id"].orEmpty()) }
    val accountRows = (0 until accounts.length()).mapNotNull { accounts.optJSONObject(it) }
    val selectedAccount = accountRows.firstOrNull { it.optString("id") == selectedAccountId }
    val title = values["title"].orEmpty().trim()
    val probability = values["probability_percent"].orEmpty().ifBlank { "10" }.toIntOrNull()
    val pipelineStage = values["stage"] ?: "research"
    val stageProbabilityValid = when (pipelineStage) { "won" -> probability == 100; "lost" -> probability == 0; else -> true }
    val valueValid = values["estimated_invoice_value"].isNullOrBlank() ||
        values["estimated_invoice_value"]?.toDoubleOrNull()?.let { it >= 0 } == true
    val decisionDate = values["expected_decision_date"].orEmpty().trim()
    val decisionDateValid = decisionDate.isBlank() || nativeJalaliDateOrNull(decisionDate) != null
    val nextActionAt = values["next_action_at"].orEmpty().trim()
    val nextActionValid = nextActionAt.isBlank() || nativeJalaliDateTimeToInstantOrNull(nextActionAt) != null
    val duplicate = (0 until records.length()).mapNotNull { records.optJSONObject(it) }.firstOrNull {
        selectedAccountId.isNotBlank() && it.optString("account_id") == selectedAccountId &&
            it.optString("title").trim().equals(title, ignoreCase = true) && title.isNotBlank()
    }
    val accountOptions = accountRows.filter {
        accountQuery.isBlank() || it.optString("account_name").contains(accountQuery.trim(), ignoreCase = true)
    }
    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "workspace-card-5", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("ایجاد فرصت تجاری", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            if (stage == 0) {
                NativeWorkflowDraftResumeButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-15", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), draftFormKey, hasDraft) { stage = it }
                Text("فرصت‌های ثبت‌شده: " + records.length() + " • سازمان‌های قابل انتخاب: " + accounts.length())
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-16", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-13", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    values.clear(); clearDraft()
                    values["opportunity_type"] = "supply_contract"
                    values["stage"] = "research"
                    values["probability_percent"] = "10"
                    values["evidence_quality"] = "unverified"
                    selectedAccountId = ""
                    accountQuery = ""
                    error = ""
                    stage = 1
                }) { Text("＋ فرصت جدید") }
            } else if (stage == 1) {
                Text("انتخاب سازمان", fontWeight = FontWeight.SemiBold)
                OutlinedTextField(value = accountQuery, onValueChange = { accountQuery = it }, modifier = Modifier.fillMaxWidth(), singleLine = true, label = { Text("جست‌وجوی سازمان") })
                if (selectedAccount != null) Text("سازمان انتخاب‌شده: " + selectedAccount.optString("account_name"), color = MaterialTheme.colorScheme.primary)
                LazyRow(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                    items(accountOptions, key = { it.optString("id") }) { account ->
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-17", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-14", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { selectedAccountId = account.optString("id"); values["account_id"] = selectedAccountId }) {
                            Text(if (selectedAccountId == account.optString("id")) "✓ " + account.optString("account_name") else account.optString("account_name"))
                        }
                    }
                }
                if (accounts.length() == 0) Text("هیچ سازمانی از منبع مجاز بارگذاری نشده است؛ ابتدا پرونده سازمان ایجاد کنید.", color = MaterialTheme.colorScheme.error)
                OutlinedTextField(value = values["title"].orEmpty(), onValueChange = { values["title"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("عنوان فرصت") })
                Text("نوع فرصت", fontWeight = FontWeight.SemiBold)
                LazyRow(horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                    items(listOf("supply_contract", "tender", "framework_agreement", "private_label", "recurring_supply", "other")) { option ->
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-18", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-15", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values["opportunity_type"] = option }) { Text(if (values["opportunity_type"] == option) "✓ " + option else option) }
                    }
                }
                Text("مرحله قیف", fontWeight = FontWeight.SemiBold)
                LazyRow(horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                    items(listOf("research", "qualified", "discovery", "supplier_check", "costing", "proposal", "negotiation", "won", "lost", "on_hold")) { option ->
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-19", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-16", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values["stage"] = option }) { Text(if (values["stage"] == option) "✓ " + option else option) }
                    }
                }
                OutlinedTextField(value = values["estimated_invoice_value"].orEmpty(), onValueChange = { values["estimated_invoice_value"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("ارزش تخمینی فاکتور (تومان)") })
                OutlinedTextField(value = values["probability_percent"].orEmpty(), onValueChange = { values["probability_percent"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("احتمال موفقیت (۰ تا ۱۰۰)") })
                OutlinedTextField(value = decisionDate, onValueChange = { values["expected_decision_date"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("تاریخ تصمیم مورد انتظار (شمسی YYYY/MM/DD)") })
                OutlinedTextField(value = values["source_url"].orEmpty(), onValueChange = { values["source_url"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("پیوند منبع فرصت") })
                OutlinedTextField(value = values["source_reference"].orEmpty(), onValueChange = { values["source_reference"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("شناسه/مرجع منبع") })
                Text("کیفیت شواهد", fontWeight = FontWeight.SemiBold)
                LazyRow(horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                    items(listOf("unverified", "secondary", "documented", "confirmed")) { option ->
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-20", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-17", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values["evidence_quality"] = option }) { Text(if (values["evidence_quality"] == option) "✓ " + option else option) }
                    }
                }
                OutlinedTextField(value = values["competitor_or_incumbent"].orEmpty(), onValueChange = { values["competitor_or_incumbent"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("تأمین‌کننده فعلی / رقیب") })
                OutlinedTextField(value = values["loss_reason"].orEmpty(), onValueChange = { values["loss_reason"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("علت از دست‌رفتن فرصت") })
                OutlinedTextField(value = values["next_step"].orEmpty(), onValueChange = { values["next_step"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("گام بعدی") })
                OutlinedTextField(value = nextActionAt, onValueChange = { values["next_action_at"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("زمان اقدام بعدی (شمسی YYYY/MM/DD HH:mm، تهران)") })
                OutlinedTextField(value = values["notes"].orEmpty(), onValueChange = { values["notes"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("یادداشت‌ها") })
                if (duplicate != null) Text("فرصت مشابه برای همین سازمان وجود دارد: " + duplicate.optString("title"), color = MaterialTheme.colorScheme.error)
                if (organizationId.isNullOrBlank()) Text("شناسه سازمان در نشست احرازشده موجود نیست.", color = MaterialTheme.colorScheme.error)
                if (!valueValid) Text("ارزش تخمینی باید عددی غیرمنفی باشد.", color = MaterialTheme.colorScheme.error)
                if (probability == null || probability !in 0..100) Text("احتمال موفقیت باید عدد صحیح بین ۰ تا ۱۰۰ باشد.", color = MaterialTheme.colorScheme.error)
                if (!stageProbabilityValid) Text("مرحله نهایی و احتمال موفقیت باید هم‌خوان باشند؛ برد=۱۰۰٪ و باخت=۰٪.", color = MaterialTheme.colorScheme.error)
                if (!decisionDateValid) Text("تاریخ تصمیم باید با قالب شمسی YYYY/MM/DD معتبر باشد.", color = MaterialTheme.colorScheme.error)
                if (!nextActionValid) Text("زمان اقدام را به شکل شمسی YYYY/MM/DD HH:mm به وقت تهران وارد کنید.", color = MaterialTheme.colorScheme.error)
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-21", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-18", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 0 }) { Text("انصراف") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-22", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-19", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 2 }, enabled = title.length >= 3 && selectedAccount != null && !organizationId.isNullOrBlank() && duplicate == null && valueValid && probability != null && probability in 0..100 && stageProbabilityValid && decisionDateValid && nextActionValid) { Text("پیش‌نمایش") }
                }
            } else {
                Text("پیش‌نمایش نهایی؛ هنوز چیزی ثبت نشده است.", fontWeight = FontWeight.SemiBold)
                Text("سازمان: " + selectedAccount?.optString("account_name").orEmpty())
                Text("عنوان: " + title)
                listOf(
                    "opportunity_type" to "نوع فرصت", "stage" to "مرحله", "estimated_invoice_value" to "ارزش تخمینی",
                    "probability_percent" to "احتمال موفقیت", "expected_decision_date" to "تاریخ تصمیم",
                    "source_url" to "منبع", "source_reference" to "مرجع منبع", "evidence_quality" to "کیفیت شواهد",
                    "competitor_or_incumbent" to "رقیب/تأمین‌کننده فعلی", "loss_reason" to "علت باخت",
                    "next_step" to "گام بعدی", "next_action_at" to "زمان اقدام بعدی", "notes" to "یادداشت"
                ).forEach { (key, label) -> values[key]?.takeIf { it.isNotBlank() }?.let { Text(label + ": " + it, style = MaterialTheme.typography.bodySmall) } }
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-23", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-20", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 1 }, enabled = !busy) { Text("اصلاح") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-24", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-21", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                        busy = true
                        error = ""
                        val payload = JSONObject()
                            .put("organization_id", organizationId)
                            .put("account_id", selectedAccountId)
                            .put("title", title)
                            .put("opportunity_type", values["opportunity_type"] ?: "supply_contract")
                            .put("stage", values["stage"] ?: "research")
                            .put("currency", "TOMAN")
                            .put("probability_percent", probability ?: 10)
                            .put("evidence_quality", values["evidence_quality"] ?: "unverified")
                        values["estimated_invoice_value"]?.trim()?.takeIf { it.isNotBlank() }?.toDoubleOrNull()?.let { payload.put("estimated_invoice_value", it) }
                        values["expected_decision_date"]?.trim()?.takeIf { it.isNotBlank() }?.let { payload.put("expected_decision_date", nativeJalaliDateOrNull(it)?.toString() ?: throw IllegalArgumentException("تاریخ شمسی تصمیم معتبر نیست.")) }
                        values["next_action_at"]?.trim()?.takeIf { it.isNotBlank() }?.let { payload.put("next_action_at", nativeJalaliDateTimeToInstantOrNull(it)?.toString() ?: throw IllegalArgumentException("موعد شمسی اقدام معتبر نیست.")) }
                        listOf("source_url", "source_reference", "competitor_or_incumbent", "loss_reason", "next_step", "notes").forEach { key ->
                            values[key]?.trim()?.takeIf { it.isNotBlank() }?.let { payload.put(key, it) }
                        }
                        scope.launch {
                            try {
                                val result = api.write("alfa.opportunities", "alfa_opportunities", "insert", payload)
                                val saved = result.optJSONObject("data") ?: result.optJSONArray("data")?.optJSONObject(0) ?: throw IllegalStateException("پاسخ ثبت فاقد رکورد است.")
                                val id = saved.optString("id")
                                if (id.isBlank()) throw IllegalStateException("شناسه فرصت دریافت نشد.")
                                val reread = api.readPage("alfa.opportunities", "alfa_opportunities", 5, JSONObject().put("id", id))
                                val rows = reread.optJSONArray("rows") ?: JSONArray()
                                val verified = (0 until rows.length()).mapNotNull { rows.optJSONObject(it) }.firstOrNull { it.optString("id") == id && it.optString("account_id") == selectedAccountId }
                                if (verified == null) throw IllegalStateException("بازخوانی فرصت و ارتباط سازمانی آن تأیید نشد.")
                                values.clear(); clearDraft()
                                selectedAccountId = ""
                                accountQuery = ""
                                stage = 0
                                onSaved()
                            } catch (e: Exception) {
                                error = e.message ?: "ثبت فرصت ناموفق بود."
                            } finally {
                                busy = false
                            }
                        }
                    }, enabled = !busy && selectedAccount != null && !organizationId.isNullOrBlank() && duplicate == null) {
                        Text(if (busy) "در حال ثبت…" else "تأیید نهایی و ثبت")
                    }
                }
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        }
    }
}

@Composable
private fun NativeAlfaRequirementsCreateForm(
    records: JSONArray,
    opportunities: JSONArray,
    api: ApiClient,
    organizationId: String?,
    onSaved: () -> Unit
) {
    val draftFormKey = "native-workflow:alfa-requirements"
    val clearDraft = rememberNativeWorkflowDraftClearer(draftFormKey)
    val values = rememberNativeWorkflowDraftValues(draftFormKey)
    val scope = rememberCoroutineScope()
    val hasDraft = nativeWorkflowDraftExists(draftFormKey)
    var stage by rememberNativeWorkflowDraftStage(draftFormKey, hasDraft)
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    var selectedOpportunityId by remember(draftFormKey) { mutableStateOf(values["opportunity_id"].orEmpty()) }
    var opportunityQuery by remember { mutableStateOf("") }
    val rows = (0 until opportunities.length()).mapNotNull { opportunities.optJSONObject(it) }
    val selected = rows.firstOrNull { it.optString("id") == selectedOpportunityId }
    val category = values["product_category"].orEmpty().trim()
    val quantity = values["estimated_monthly_quantity"].orEmpty().trim()
    val unitPrice = values["estimated_unit_price"].orEmpty().trim()
    val targetPrice = values["target_unit_price"].orEmpty().trim()
    val numericValid = listOf(quantity, unitPrice, targetPrice).all { it.isBlank() || it.toDoubleOrNull()?.let { n -> n >= 0 } == true }
    val hasEstimate = quantity.isNotBlank() || unitPrice.isNotBlank() || targetPrice.isNotBlank()
    val source = values["source_note"].orEmpty().trim()
    val duplicate = (0 until records.length()).mapNotNull { records.optJSONObject(it) }.any {
        it.optString("opportunity_id") == selectedOpportunityId &&
            it.optString("product_category").equals(category, true) && category.isNotBlank()
    }
    val filtered = rows.filter { opportunityQuery.isBlank() || it.optString("title").contains(opportunityQuery, true) }
    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "workspace-card-6", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("نیازسنجی فرصت", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            if (stage == 0) {
                NativeWorkflowDraftResumeButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-25", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), draftFormKey, hasDraft) { stage = it }
                Text("نیازهای ثبت‌شده: " + records.length())
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-26", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-22", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    values.clear(); clearDraft()
                    values["unit"] = "kg"
                    values["certainty"] = "estimated"
                    selectedOpportunityId = ""
                    opportunityQuery = ""
                    error = ""
                    stage = 1
                }) { Text("＋ ثبت نیاز جدید") }
            } else if (stage == 1) {
                OutlinedTextField(value = opportunityQuery, onValueChange = { opportunityQuery = it }, modifier = Modifier.fillMaxWidth(), label = { Text("جست‌وجوی فرصت") })
                LazyRow(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                    items(filtered, key = { it.optString("id") }) { item ->
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-27", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-23", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { selectedOpportunityId = item.optString("id"); values["opportunity_id"] = selectedOpportunityId }) {
                            Text(if (selectedOpportunityId == item.optString("id")) "✓ " + item.optString("title") else item.optString("title"))
                        }
                    }
                }
                OutlinedTextField(value = category, onValueChange = { values["product_category"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("دسته محصول / خدمت *") })
                OutlinedTextField(value = values["product_specification"].orEmpty(), onValueChange = { values["product_specification"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("مشخصات فنی") })
                OutlinedTextField(value = quantity, onValueChange = { values["estimated_monthly_quantity"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("مقدار ماهانه برآوردی") })
                LazyRow(horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                    items(listOf("kg", "unit", "liter", "ton", "box", "service", "other")) { unit ->
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-28", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-24", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values["unit"] = unit }) { Text(if ((values["unit"] ?: "kg") == unit) "✓ " + unit else unit) }
                    }
                }
                OutlinedTextField(value = unitPrice, onValueChange = { values["estimated_unit_price"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("قیمت واحد برآوردی (تومان)") })
                OutlinedTextField(value = targetPrice, onValueChange = { values["target_unit_price"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("قیمت واحد هدف (تومان)") })
                OutlinedTextField(value = values["delivery_frequency"].orEmpty(), onValueChange = { values["delivery_frequency"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("تناوب تحویل") })
                OutlinedTextField(value = values["packaging_requirements"].orEmpty(), onValueChange = { values["packaging_requirements"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("الزامات بسته‌بندی") })
                OutlinedTextField(value = values["quality_or_brand_requirements"].orEmpty(), onValueChange = { values["quality_or_brand_requirements"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("کیفیت / برند / استاندارد") })
                LazyRow(horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                    items(listOf("estimated", "customer_stated", "documented", "confirmed")) { certainty ->
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-29", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-25", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values["certainty"] = certainty }) { Text(if ((values["certainty"] ?: "estimated") == certainty) "✓ " + certainty else certainty) }
                    }
                }
                OutlinedTextField(value = source, onValueChange = { values["source_note"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text(if (hasEstimate) "منبع اعداد / مبنای برآورد *" else "منبع یا توضیح") })
                OutlinedTextField(value = values["notes"].orEmpty(), onValueChange = { values["notes"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("یادداشت‌ها و فرضیات") })
                if (selected == null) Text("انتخاب فرصت معتبر الزامی است.", color = MaterialTheme.colorScheme.error)
                if (organizationId.isNullOrBlank()) Text("شناسه سازمان در نشست موجود نیست.", color = MaterialTheme.colorScheme.error)
                if (!numericValid) Text("مقدار و قیمت باید عددی غیرمنفی باشند.", color = MaterialTheme.colorScheme.error)
                if (hasEstimate && source.isBlank()) Text("برای اعداد برآوردی، منبع یا مبنا را وارد کنید.", color = MaterialTheme.colorScheme.error)
                if (duplicate) Text("نیاز مشابه برای این فرصت در رکوردهای بارگذاری‌شده وجود دارد.", color = MaterialTheme.colorScheme.error)
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-30", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-26", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 0 }) { Text("انصراف") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-31", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-27", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 2 }, enabled = category.length >= 2 && selected != null && !organizationId.isNullOrBlank() && numericValid && (!hasEstimate || source.isNotBlank()) && !duplicate) { Text("پیش‌نمایش") }
                }
            } else {
                Text("پیش‌نمایش نهایی؛ هنوز چیزی ثبت نشده است.", fontWeight = FontWeight.SemiBold)
                Text("فرصت: " + selected?.optString("title").orEmpty())
                Text("دسته: " + category)
                listOf("product_specification", "estimated_monthly_quantity", "unit", "estimated_unit_price", "target_unit_price", "delivery_frequency", "packaging_requirements", "quality_or_brand_requirements", "certainty").forEach { key ->
                    values[key]?.takeIf { it.isNotBlank() }?.let { Text(key + ": " + it, style = MaterialTheme.typography.bodySmall) }
                }
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-32", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-28", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 1 }, enabled = !busy) { Text("اصلاح") }
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-33", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-29", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    busy = true
                    error = ""
                    val notes = listOf(source.takeIf { it.isNotBlank() }?.let { "منبع/مبنای اعداد: " + it }, values["notes"]?.takeIf { it.isNotBlank() }).filterNotNull().joinToString("\n")
                    val payload = JSONObject()
                        .put("organization_id", organizationId)
                        .put("opportunity_id", selectedOpportunityId)
                        .put("product_category", category)
                        .put("unit", values["unit"] ?: "kg")
                        .put("certainty", values["certainty"] ?: "estimated")
                    values["product_specification"]?.takeIf { it.isNotBlank() }?.let { payload.put("product_specification", it) }
                    quantity.toDoubleOrNull()?.let { payload.put("estimated_monthly_quantity", it) }
                    unitPrice.toDoubleOrNull()?.let { payload.put("estimated_unit_price", it) }
                    targetPrice.toDoubleOrNull()?.let { payload.put("target_unit_price", it) }
                    listOf("delivery_frequency", "packaging_requirements", "quality_or_brand_requirements").forEach { key ->
                        values[key]?.takeIf { it.isNotBlank() }?.let { payload.put(key, it) }
                    }
                    if (notes.isNotBlank()) payload.put("notes", notes)
                    scope.launch {
                        try {
                            val result = api.write("alfa.requirements", "alfa_requirements", "insert", payload)
                            val saved = result.optJSONObject("data") ?: result.optJSONArray("data")?.optJSONObject(0) ?: throw IllegalStateException("پاسخ ثبت فاقد رکورد است.")
                            val id = saved.optString("id")
                            if (id.isBlank()) throw IllegalStateException("شناسه نیازسنجی دریافت نشد.")
                            val reread = api.readPage("alfa.requirements", "alfa_requirements", 5, JSONObject().put("id", id))
                            val rereadRows = reread.optJSONArray("rows") ?: JSONArray()
                            val verified = (0 until rereadRows.length()).mapNotNull { rereadRows.optJSONObject(it) }.any {
                                it.optString("id") == id && it.optString("opportunity_id") == selectedOpportunityId
                            }
                            if (!verified) throw IllegalStateException("بازخوانی نیازسنجی و ارتباط آن با فرصت تأیید نشد.")
                            values.clear(); clearDraft()
                            selectedOpportunityId = ""
                            opportunityQuery = ""
                            stage = 0
                            onSaved()
                        } catch (e: Exception) {
                            error = e.message ?: "ثبت نیازسنجی ناموفق بود."
                        } finally {
                            busy = false
                        }
                    }
                }, enabled = !busy && selected != null && !organizationId.isNullOrBlank() && !duplicate) {
                    Text(if (busy) "در حال ثبت…" else "تأیید نهایی و ثبت")
                }
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        }
    }
}

@Composable
private fun NativeAlfaSuppliersCreateForm(
    records: JSONArray,
    api: ApiClient,
    organizationId: String?,
    onSaved: () -> Unit
) {
    val draftFormKey = "native-workflow:alfa-suppliers"
    val clearDraft = rememberNativeWorkflowDraftClearer(draftFormKey)
    val values = rememberNativeWorkflowDraftValues(draftFormKey)
    val scope = rememberCoroutineScope()
    val hasDraft = nativeWorkflowDraftExists(draftFormKey)
    var stage by rememberNativeWorkflowDraftStage(draftFormKey, hasDraft)
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    val name = values["supplier_name"].orEmpty().trim()
    val type = values["supplier_type"] ?: "manufacturer"
    val status = values["verification_status"] ?: "unverified"
    val duplicate = (0 until records.length()).mapNotNull { records.optJSONObject(it) }.any { it.optString("supplier_name").equals(name, true) && name.isNotBlank() }
    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "workspace-card-7", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("ثبت تأمین‌کننده", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            if (stage == 0) {
                NativeWorkflowDraftResumeButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-34", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), draftFormKey, hasDraft) { stage = it }
                Text("تأمین‌کنندگان ثبت‌شده: " + records.length())
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-35", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-30", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values.clear(); clearDraft(); values["supplier_type"] = "manufacturer"; values["verification_status"] = "unverified"; error = ""; stage = 1 }) { Text("＋ تأمین‌کننده جدید") }
            } else if (stage == 1) {
                OutlinedTextField(value = name, onValueChange = { values["supplier_name"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("نام تأمین‌کننده *") })
                LazyRow(horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                    items(listOf("manufacturer", "roaster", "wholesaler", "importer", "distributor", "logistics", "other")) { option ->
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-36", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-31", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values["supplier_type"] = option }) { Text(if (type == option) "✓ " + option else option) }
                    }
                }
                OutlinedTextField(value = values["province"].orEmpty(), onValueChange = { values["province"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("استان") })
                OutlinedTextField(value = values["city"].orEmpty(), onValueChange = { values["city"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("شهر") })
                OutlinedTextField(value = values["product_categories"].orEmpty(), onValueChange = { values["product_categories"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("دسته‌های محصول (با ویرگول جدا کنید)") })
                OutlinedTextField(value = values["contact_name"].orEmpty(), onValueChange = { values["contact_name"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("نام رابط") })
                OutlinedTextField(value = values["contact_phone"].orEmpty(), onValueChange = { values["contact_phone"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("تلفن رابط") })
                OutlinedTextField(value = values["website"].orEmpty(), onValueChange = { values["website"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("وب‌سایت") })
                OutlinedTextField(value = values["capacity_notes"].orEmpty(), onValueChange = { values["capacity_notes"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("ظرفیت و توان تأمین") })
                OutlinedTextField(value = values["payment_terms"].orEmpty(), onValueChange = { values["payment_terms"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("شرایط پرداخت") })
                OutlinedTextField(value = values["delivery_terms"].orEmpty(), onValueChange = { values["delivery_terms"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("شرایط تحویل") })
                LazyRow(horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                    items(listOf("unverified", "contacted", "verified", "approved", "blocked")) { option ->
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-37", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-32", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values["verification_status"] = option }) { Text(if (status == option) "✓ " + option else option) }
                    }
                }
                OutlinedTextField(value = values["notes"].orEmpty(), onValueChange = { values["notes"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("یادداشت و منبع بررسی") })
                if (duplicate) Text("تأمین‌کننده‌ای با همین نام در رکوردهای بارگذاری‌شده وجود دارد.", color = MaterialTheme.colorScheme.error)
                if (organizationId.isNullOrBlank()) Text("شناسه سازمان در نشست موجود نیست.", color = MaterialTheme.colorScheme.error)
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-38", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-33", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 0 }) { Text("انصراف") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-39", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-34", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 2 }, enabled = name.length >= 2 && !duplicate && !organizationId.isNullOrBlank()) { Text("پیش‌نمایش") }
                }
            } else {
                Text("پیش‌نمایش نهایی؛ هنوز چیزی ثبت نشده است.", fontWeight = FontWeight.SemiBold)
                Text("نام: " + name + " • نوع: " + type + " • وضعیت: " + status)
                values.filterKeys { it != "supplier_name" }.forEach { (key, value) -> if (value.isNotBlank()) Text(key + ": " + value, style = MaterialTheme.typography.bodySmall) }
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-40", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-35", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 1 }, enabled = !busy) { Text("اصلاح") }
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-41", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-36", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    busy = true
                    error = ""
                    val categories = values["product_categories"].orEmpty().split(",").map { it.trim() }.filter { it.isNotBlank() }.distinct()
                    val payload = JSONObject().put("organization_id", organizationId).put("supplier_name", name).put("supplier_type", type).put("verification_status", status).put("product_categories", JSONArray(categories))
                    listOf("province", "city", "contact_name", "contact_phone", "website", "capacity_notes", "payment_terms", "delivery_terms", "notes").forEach { key -> values[key]?.trim()?.takeIf { it.isNotBlank() }?.let { payload.put(key, it) } }
                    scope.launch {
                        try {
                            val result = api.write("alfa.suppliers", "alfa_suppliers", "insert", payload)
                            val saved = result.optJSONObject("data") ?: result.optJSONArray("data")?.optJSONObject(0) ?: throw IllegalStateException("پاسخ ثبت فاقد رکورد است.")
                            val id = saved.optString("id")
                            if (id.isBlank()) throw IllegalStateException("شناسه تأمین‌کننده دریافت نشد.")
                            val reread = api.readPage("alfa.suppliers", "alfa_suppliers", 5, JSONObject().put("id", id))
                            val rows = reread.optJSONArray("rows") ?: JSONArray()
                            if ((0 until rows.length()).mapNotNull { rows.optJSONObject(it) }.none { it.optString("id") == id }) throw IllegalStateException("بازخوانی تأمین‌کننده تأیید نشد.")
                            values.clear(); clearDraft(); stage = 0; onSaved()
                        } catch (e: Exception) { error = e.message ?: "ثبت تأمین‌کننده ناموفق بود." }
                        finally { busy = false }
                    }
                }, enabled = !busy && !duplicate && !organizationId.isNullOrBlank()) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی و ثبت") }
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        }
    }
}

@Composable
private fun NativeAlfaQuotesCreateForm(
    records: JSONArray,
    suppliers: JSONArray,
    opportunities: JSONArray,
    api: ApiClient,
    organizationId: String?,
    onSaved: () -> Unit
) {
    val draftFormKey = "native-workflow:alfa-quotes"
    val clearDraft = rememberNativeWorkflowDraftClearer(draftFormKey)
    val values = rememberNativeWorkflowDraftValues(draftFormKey)
    val scope = rememberCoroutineScope()
    val hasDraft = nativeWorkflowDraftExists(draftFormKey)
    var stage by rememberNativeWorkflowDraftStage(draftFormKey, hasDraft)
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    var supplierId by remember { mutableStateOf("") }
    var opportunityId by remember { mutableStateOf("") }
    val supplierRows = (0 until suppliers.length()).mapNotNull { suppliers.optJSONObject(it) }
    val opportunityRows = (0 until opportunities.length()).mapNotNull { opportunities.optJSONObject(it) }
    val supplier = supplierRows.firstOrNull { it.optString("id") == supplierId }
    val opportunity = opportunityRows.firstOrNull { it.optString("id") == opportunityId }
    val product = values["product_or_service"].orEmpty().trim()
    val price = values["unit_price"].orEmpty().trim().toDoubleOrNull()
    val minQty = values["minimum_order_quantity"].orEmpty().trim()
    val shipping = values["shipping_cost"].orEmpty().trim()
    val lead = values["lead_time_days"].orEmpty().trim()
    val validNumbers = price != null && price >= 0 &&
        (minQty.isBlank() || minQty.toDoubleOrNull()?.let { it >= 0 } == true) &&
        (shipping.isBlank() || shipping.toDoubleOrNull()?.let { it >= 0 } == true) &&
        (lead.isBlank() || lead.toIntOrNull()?.let { it >= 0 } == true)
    val date = values["quote_valid_until"].orEmpty().trim()
    val dateValid = date.isBlank() || nativeJalaliDateOrNull(date) != null
    val status = values["quote_status"] ?: "received"
    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "workspace-card-8", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("ثبت استعلام و قیمت تأمین", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            if (stage == 0) {
                NativeWorkflowDraftResumeButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-42", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), draftFormKey, hasDraft) { stage = it }
                Text("استعلام‌های ثبت‌شده: " + records.length())
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-43", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-37", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values.clear(); clearDraft(); values["unit"] = "kg"; values["currency"] = "TOMAN"; values["quote_status"] = "received"; supplierId = ""; opportunityId = ""; error = ""; stage = 1 }) { Text("＋ ثبت قیمت دریافتی") }
            } else if (stage == 1) {
                Text("تأمین‌کننده *", fontWeight = FontWeight.SemiBold)
                LazyRow(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                    items(supplierRows, key = { it.optString("id") }) { item ->
                        val id = item.optString("id")
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-44", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-38", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { supplierId = id }) { Text(if (supplierId == id) "✓ " + item.optString("supplier_name") else item.optString("supplier_name")) }
                    }
                }
                Text("فرصت مرتبط (اختیاری)", fontWeight = FontWeight.SemiBold)
                LazyRow(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                    items(opportunityRows, key = { it.optString("id") }) { item ->
                        val id = item.optString("id")
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-45", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-39", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { opportunityId = if (opportunityId == id) "" else id }) { Text(if (opportunityId == id) "✓ " + item.optString("title") else item.optString("title")) }
                    }
                }
                OutlinedTextField(value = product, onValueChange = { values["product_or_service"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("محصول یا خدمت *") })
                OutlinedTextField(value = values["specification"].orEmpty(), onValueChange = { values["specification"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("مشخصات و مبنای مقایسه") })
                OutlinedTextField(value = price?.toString() ?: values["unit_price"].orEmpty(), onValueChange = { values["unit_price"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("قیمت واحد *") })
                OutlinedTextField(value = minQty, onValueChange = { values["minimum_order_quantity"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("حداقل مقدار سفارش") })
                OutlinedTextField(value = shipping, onValueChange = { values["shipping_cost"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("هزینه حمل") })
                OutlinedTextField(value = lead, onValueChange = { values["lead_time_days"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("زمان تأمین (روز)") })
                OutlinedTextField(value = date, onValueChange = { values["quote_valid_until"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("اعتبار قیمت تا (شمسی YYYY/MM/DD)") })
                OutlinedTextField(value = values["payment_terms"].orEmpty(), onValueChange = { values["payment_terms"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("شرایط پرداخت") })
                OutlinedTextField(value = values["source_reference"].orEmpty(), onValueChange = { values["source_reference"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("مرجع واقعی استعلام / سند") })
                LazyRow(horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                    items(listOf("requested", "received", "under_review", "approved", "rejected", "expired")) { option ->
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-46", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-40", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values["quote_status"] = option }) { Text(if (status == option) "✓ " + option else option) }
                    }
                }
                OutlinedTextField(value = values["notes"].orEmpty(), onValueChange = { values["notes"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("یادداشت‌ها") })
                if (supplier == null) Text("انتخاب تأمین‌کننده معتبر الزامی است.", color = MaterialTheme.colorScheme.error)
                if (price == null || !validNumbers) Text("قیمت واحد اجباری و تمام مقادیر عددی باید غیرمنفی باشند.", color = MaterialTheme.colorScheme.error)
                if (!dateValid) Text("تاریخ اعتبار باید شمسی YYYY/MM/DD معتبر باشد.", color = MaterialTheme.colorScheme.error)
                if (organizationId.isNullOrBlank()) Text("شناسه سازمان در نشست موجود نیست.", color = MaterialTheme.colorScheme.error)
                if (values["source_reference"].isNullOrBlank()) Text("مرجع واقعی قیمت دریافتی را ثبت کنید.", color = MaterialTheme.colorScheme.error)
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-47", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-41", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 0 }) { Text("انصراف") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-48", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-42", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 2 }, enabled = supplier != null && product.length >= 2 && validNumbers && dateValid && !organizationId.isNullOrBlank() && !values["source_reference"].isNullOrBlank()) { Text("پیش‌نمایش") }
                }
            } else {
                Text("پیش‌نمایش نهایی؛ هنوز چیزی ثبت نشده است.", fontWeight = FontWeight.SemiBold)
                Text("تأمین‌کننده: " + supplier?.optString("supplier_name").orEmpty())
                Text("فرصت: " + opportunity?.optString("title").orEmpty())
                Text("محصول: " + product + " • قیمت واحد: " + price)
                Text("وضعیت: " + status + " • اعتبار: " + date)
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-49", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-43", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 1 }, enabled = !busy) { Text("اصلاح") }
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-50", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-44", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    busy = true
                    error = ""
                    val payload = JSONObject().put("organization_id", organizationId).put("supplier_id", supplierId)
                        .put("product_or_service", product).put("unit_price", price).put("unit", values["unit"] ?: "kg")
                        .put("currency", "TOMAN").put("quote_status", status)
                    if (opportunityId.isNotBlank()) payload.put("opportunity_id", opportunityId)
                    listOf("specification", "payment_terms", "source_reference", "notes").forEach { key -> values[key]?.trim()?.takeIf { it.isNotBlank() }?.let { payload.put(key, it) } }
                    date.takeIf { it.isNotBlank() }?.let { payload.put("quote_valid_until", nativeJalaliDateOrNull(it)?.toString() ?: throw IllegalArgumentException("تاریخ شمسی اعتبار استعلام معتبر نیست.")) }
                    minQty.toDoubleOrNull()?.let { payload.put("minimum_order_quantity", it) }
                    shipping.toDoubleOrNull()?.let { payload.put("shipping_cost", it) }
                    lead.toIntOrNull()?.let { payload.put("lead_time_days", it) }
                    scope.launch {
                        try {
                            val result = api.write("alfa.quotes", "alfa_supplier_quotes", "insert", payload)
                            val saved = result.optJSONObject("data") ?: result.optJSONArray("data")?.optJSONObject(0) ?: throw IllegalStateException("پاسخ ثبت فاقد رکورد است.")
                            val id = saved.optString("id")
                            if (id.isBlank()) throw IllegalStateException("شناسه استعلام دریافت نشد.")
                            val reread = api.readPage("alfa.quotes", "alfa_supplier_quotes", 5, JSONObject().put("id", id))
                            val rows = reread.optJSONArray("rows") ?: JSONArray()
                            if ((0 until rows.length()).mapNotNull { rows.optJSONObject(it) }.none { it.optString("id") == id && it.optString("supplier_id") == supplierId }) throw IllegalStateException("بازخوانی استعلام و تأمین‌کننده تأیید نشد.")
                            values.clear(); clearDraft(); supplierId = ""; opportunityId = ""; stage = 0; onSaved()
                        } catch (e: Exception) { error = e.message ?: "ثبت استعلام ناموفق بود." }
                        finally { busy = false }
                    }
                }, enabled = !busy && supplier != null && !organizationId.isNullOrBlank()) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی و ثبت") }
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        }
    }
}

@Composable
private fun NativeAlfaProposalsCreateForm(
    records: JSONArray,
    opportunities: JSONArray,
    api: ApiClient,
    organizationId: String?,
    onSaved: () -> Unit
) {
    val draftFormKey = "native-workflow:alfa-proposals"
    val clearDraft = rememberNativeWorkflowDraftClearer(draftFormKey)
    val values = rememberNativeWorkflowDraftValues(draftFormKey)
    val scope = rememberCoroutineScope()
    val hasDraft = nativeWorkflowDraftExists(draftFormKey)
    var stage by rememberNativeWorkflowDraftStage(draftFormKey, hasDraft)
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    var opportunityId by remember { mutableStateOf("") }
    val opportunityRows = (0 until opportunities.length()).mapNotNull { opportunities.optJSONObject(it) }
    val opportunity = opportunityRows.firstOrNull { it.optString("id") == opportunityId }
    val type = values["proposal_type"] ?: "commercial"
    val status = values["status"] ?: "draft"
    val total = values["total_value"].orEmpty().trim()
    val margin = values["gross_margin_percent"].orEmpty().trim()
    val validity = values["validity_until"].orEmpty().trim()
    val numbersValid = (total.isBlank() || total.toDoubleOrNull()?.let { it >= 0 } == true) &&
        (margin.isBlank() || margin.toDoubleOrNull()?.let { it in 0.0..100.0 } == true)
    val dateValid = validity.isBlank() || nativeJalaliDateOrNull(validity) != null
    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "workspace-card-9", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("تهیه پیشنهاد تجاری", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            if (stage == 0) {
                NativeWorkflowDraftResumeButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-51", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), draftFormKey, hasDraft) { stage = it }
                Text("پیشنهادهای ثبت‌شده: " + records.length())
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-52", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-45", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values.clear(); clearDraft(); values["proposal_type"] = "commercial"; values["status"] = "draft"; opportunityId = ""; error = ""; stage = 1 }) { Text("＋ پیش‌نویس پیشنهاد جدید") }
            } else if (stage == 1) {
                Text("انتخاب فرصت واجد صلاحیت *", fontWeight = FontWeight.SemiBold)
                LazyRow(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                    items(opportunityRows, key = { it.optString("id") }) { item ->
                        val id = item.optString("id")
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-53", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-46", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { opportunityId = id }) { Text(if (opportunityId == id) "✓ " + item.optString("title") else item.optString("title")) }
                    }
                }
                OutlinedTextField(value = values["proposal_code"].orEmpty(), onValueChange = { values["proposal_code"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("کد نسخه پیشنهاد") })
                LazyRow(horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                    items(listOf("commercial", "technical", "final_offer", "contract_draft")) { option ->
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-54", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-47", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values["proposal_type"] = option }) { Text(if (type == option) "✓ " + option else option) }
                    }
                }
                OutlinedTextField(value = total, onValueChange = { values["total_value"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("ارزش کل پیشنهاد (تومان)") })
                OutlinedTextField(value = margin, onValueChange = { values["gross_margin_percent"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("حاشیه سود ناخالص (۰ تا ۱۰۰٪)") })
                OutlinedTextField(value = validity, onValueChange = { values["validity_until"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("اعتبار پیشنهاد تا (شمسی YYYY/MM/DD)") })
                OutlinedTextField(value = values["delivery_terms"].orEmpty(), onValueChange = { values["delivery_terms"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("شرایط و زمان‌بندی تحویل") })
                OutlinedTextField(value = values["payment_terms"].orEmpty(), onValueChange = { values["payment_terms"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("شرایط پرداخت") })
                OutlinedTextField(value = values["document_ref"].orEmpty(), onValueChange = { values["document_ref"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("مرجع سند / فایل پیشنهاد") })
                OutlinedTextField(value = values["notes"].orEmpty(), onValueChange = { values["notes"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("دامنه، تعهدات، استثناها و یادداشت‌ها") })
                Text("وضعیت اولیه فقط پیش‌نویس است؛ ارسال بیرونی از این فرم انجام نمی‌شود.", style = MaterialTheme.typography.bodySmall)
                if (opportunity == null) Text("اتصال به فرصت معتبر الزامی است.", color = MaterialTheme.colorScheme.error)
                if (!numbersValid) Text("ارزش باید غیرمنفی و حاشیه سود بین ۰ تا ۱۰۰ باشد.", color = MaterialTheme.colorScheme.error)
                if (!dateValid) Text("تاریخ اعتبار معتبر نیست.", color = MaterialTheme.colorScheme.error)
                if (organizationId.isNullOrBlank()) Text("شناسه سازمان در نشست موجود نیست.", color = MaterialTheme.colorScheme.error)
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-55", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-48", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 0 }) { Text("انصراف") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-56", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-49", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 2 }, enabled = opportunity != null && !organizationId.isNullOrBlank() && numbersValid && dateValid) { Text("پیش‌نمایش") }
                }
            } else {
                Text("پیش‌نمایش نهایی؛ هنوز چیزی ثبت نشده است.", fontWeight = FontWeight.SemiBold)
                Text("فرصت: " + opportunity?.optString("title").orEmpty())
                Text("نوع: " + type + " • وضعیت: draft")
                listOf("proposal_code", "total_value", "gross_margin_percent", "validity_until", "delivery_terms", "payment_terms", "document_ref", "notes").forEach { key ->
                    values[key]?.takeIf { it.isNotBlank() }?.let { Text(key + ": " + it, style = MaterialTheme.typography.bodySmall) }
                }
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-57", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-50", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 1 }, enabled = !busy) { Text("اصلاح") }
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-58", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-51", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    busy = true
                    error = ""
                    val payload = JSONObject().put("organization_id", organizationId).put("opportunity_id", opportunityId)
                        .put("proposal_type", type).put("status", "draft").put("currency", "TOMAN")
                    listOf("proposal_code", "delivery_terms", "payment_terms", "document_ref", "notes").forEach { key ->
                        values[key]?.trim()?.takeIf { it.isNotBlank() }?.let { payload.put(key, it) }
                    }
                    total.toDoubleOrNull()?.let { payload.put("total_value", it) }
                    margin.toDoubleOrNull()?.let { payload.put("gross_margin_percent", it) }
                    validity.takeIf { it.isNotBlank() }?.let { payload.put("validity_until", nativeJalaliDateOrNull(it)?.toString() ?: throw IllegalArgumentException("تاریخ شمسی اعتبار پیشنهاد معتبر نیست.")) }
                    scope.launch {
                        try {
                            val result = api.write("alfa.proposals", "alfa_proposals", "insert", payload)
                            val saved = result.optJSONObject("data") ?: result.optJSONArray("data")?.optJSONObject(0) ?: throw IllegalStateException("پاسخ ثبت فاقد رکورد است.")
                            val id = saved.optString("id")
                            if (id.isBlank()) throw IllegalStateException("شناسه پیشنهاد دریافت نشد.")
                            val reread = api.readPage("alfa.proposals", "alfa_proposals", 5, JSONObject().put("id", id))
                            val rows = reread.optJSONArray("rows") ?: JSONArray()
                            if ((0 until rows.length()).mapNotNull { rows.optJSONObject(it) }.none { it.optString("id") == id && it.optString("opportunity_id") == opportunityId && it.optString("status") == "draft" }) throw IllegalStateException("بازخوانی پیش‌نویس پیشنهاد تأیید نشد.")
                            values.clear(); clearDraft(); opportunityId = ""; stage = 0; onSaved()
                        } catch (e: Exception) { error = e.message ?: "ثبت پیش‌نویس پیشنهاد ناموفق بود." }
                        finally { busy = false }
                    }
                }, enabled = !busy && opportunity != null && !organizationId.isNullOrBlank()) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی و ثبت پیش‌نویس") }
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        }
    }
}

@Composable
private fun NativeAlfaFollowupsCreateForm(
    records: JSONArray,
    accounts: JSONArray,
    opportunities: JSONArray,
    api: ApiClient,
    organizationId: String?,
    onSaved: () -> Unit
) {
    val draftFormKey = "native-workflow:alfa-followups"
    val clearDraft = rememberNativeWorkflowDraftClearer(draftFormKey)
    val values = rememberNativeWorkflowDraftValues(draftFormKey)
    val scope = rememberCoroutineScope()
    val hasDraft = nativeWorkflowDraftExists(draftFormKey)
    var stage by rememberNativeWorkflowDraftStage(draftFormKey, hasDraft)
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    var accountId by remember { mutableStateOf("") }
    var opportunityId by remember { mutableStateOf("") }
    val accountRows = (0 until accounts.length()).mapNotNull { accounts.optJSONObject(it) }
    val opportunityRows = (0 until opportunities.length()).mapNotNull { opportunities.optJSONObject(it) }
    val account = accountRows.firstOrNull { it.optString("id") == accountId }
    val opportunity = opportunityRows.firstOrNull { it.optString("id") == opportunityId && it.optString("account_id") == accountId }
    val channel = values["channel"] ?: "call"
    val nextAction = values["next_action"].orEmpty().trim()
    val nextAt = values["next_action_at"].orEmpty().trim()
    val nextAtValid = nextAt.isBlank() || nativeJalaliDateTimeToInstantOrNull(nextAt) != null
    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "workspace-card-10", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("ثبت پیگیری و مذاکره", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            if (stage == 0) {
                NativeWorkflowDraftResumeButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-59", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), draftFormKey, hasDraft) { stage = it }
                Text("تعاملات ثبت‌شده: " + records.length())
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-60", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-52", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values.clear(); clearDraft(); values["channel"] = "call"; accountId = ""; opportunityId = ""; error = ""; stage = 1 }) { Text("＋ ثبت تعامل جدید") }
            } else if (stage == 1) {
                Text("انتخاب سازمان *", fontWeight = FontWeight.SemiBold)
                LazyRow(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                    items(accountRows, key = { it.optString("id") }) { item ->
                        val id = item.optString("id")
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-61", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-53", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { accountId = id; opportunityId = "" }) { Text(if (accountId == id) "✓ " + item.optString("account_name") else item.optString("account_name")) }
                    }
                }
                if (account != null) {
                    Text("فرصت مرتبط (اختیاری)", fontWeight = FontWeight.SemiBold)
                    LazyRow(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                        items(opportunityRows.filter { it.optString("account_id") == accountId }, key = { it.optString("id") }) { item ->
                            val id = item.optString("id")
                            TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-62", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-54", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { opportunityId = if (opportunityId == id) "" else id }) { Text(if (opportunityId == id) "✓ " + item.optString("title") else item.optString("title")) }
                        }
                    }
                }
                OutlinedTextField(value = values["contact_name"].orEmpty(), onValueChange = { values["contact_name"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("نام مخاطب") })
                OutlinedTextField(value = values["contact_role"].orEmpty(), onValueChange = { values["contact_role"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("سمت مخاطب") })
                LazyRow(horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                    items(listOf("call", "email", "meeting", "visit", "messaging", "tender_portal", "other")) { option ->
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-63", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-55", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values["channel"] = option }) { Text(if (channel == option) "✓ " + option else option) }
                    }
                }
                OutlinedTextField(value = values["outcome"].orEmpty(), onValueChange = { values["outcome"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("نتیجه تعامل") })
                OutlinedTextField(value = values["objection"].orEmpty(), onValueChange = { values["objection"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("مانع یا اعتراض") })
                OutlinedTextField(value = values["commitment"].orEmpty(), onValueChange = { values["commitment"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("تعهد دوطرف") })
                OutlinedTextField(value = nextAction, onValueChange = { values["next_action"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("اقدام بعدی قابل سنجش *") })
                OutlinedTextField(value = nextAt, onValueChange = { values["next_action_at"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("موعد اقدام (شمسی YYYY/MM/DD HH:mm، تهران)") })
                if (account == null) Text("انتخاب سازمان معتبر الزامی است.", color = MaterialTheme.colorScheme.error)
                if (nextAction.length < 3) Text("اقدام بعدی قابل سنجش را مشخص کنید.", color = MaterialTheme.colorScheme.error)
                if (!nextAtValid) Text("موعد را به شکل شمسی YYYY/MM/DD HH:mm به وقت تهران وارد کنید.", color = MaterialTheme.colorScheme.error)
                if (organizationId.isNullOrBlank()) Text("شناسه سازمان در نشست موجود نیست.", color = MaterialTheme.colorScheme.error)
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-64", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-56", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 0 }) { Text("انصراف") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-65", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-57", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 2 }, enabled = account != null && nextAction.length >= 3 && nextAtValid && !organizationId.isNullOrBlank()) { Text("پیش‌نمایش") }
                }
            } else {
                Text("پیش‌نمایش نهایی؛ هنوز چیزی ثبت نشده است.", fontWeight = FontWeight.SemiBold)
                Text("سازمان: " + account?.optString("account_name").orEmpty())
                Text("فرصت: " + opportunity?.optString("title").orEmpty())
                Text("کانال: " + channel + " • اقدام بعدی: " + nextAction)
                listOf("contact_name", "contact_role", "outcome", "objection", "commitment", "next_action_at").forEach { key ->
                    values[key]?.takeIf { it.isNotBlank() }?.let { Text(key + ": " + it, style = MaterialTheme.typography.bodySmall) }
                }
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-66", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-58", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 1 }, enabled = !busy) { Text("اصلاح") }
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-67", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-59", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    busy = true
                    error = ""
                    val payload = JSONObject().put("organization_id", organizationId).put("account_id", accountId).put("channel", channel).put("next_action", nextAction)
                    if (opportunityId.isNotBlank()) payload.put("opportunity_id", opportunityId)
                    listOf("contact_name", "contact_role", "outcome", "objection", "commitment", "next_action_at").forEach { key ->
                        values[key]?.trim()?.takeIf { it.isNotBlank() }?.let { if (key == "next_action_at") payload.put(key, nativeJalaliDateTimeToInstantOrNull(it)?.toString() ?: throw IllegalArgumentException("موعد شمسی اقدام معتبر نیست.")) else payload.put(key, it) }
                    }
                    scope.launch {
                        try {
                            val result = api.write("alfa.followups", "alfa_followups", "insert", payload)
                            val saved = result.optJSONObject("data") ?: result.optJSONArray("data")?.optJSONObject(0) ?: throw IllegalStateException("پاسخ ثبت فاقد رکورد است.")
                            val id = saved.optString("id")
                            if (id.isBlank()) throw IllegalStateException("شناسه پیگیری دریافت نشد.")
                            val reread = api.readPage("alfa.followups", "alfa_followups", 5, JSONObject().put("id", id))
                            val rows = reread.optJSONArray("rows") ?: JSONArray()
                            if ((0 until rows.length()).mapNotNull { rows.optJSONObject(it) }.none { it.optString("id") == id && it.optString("account_id") == accountId }) throw IllegalStateException("بازخوانی پیگیری و ارتباط سازمانی تأیید نشد.")
                            values.clear(); clearDraft(); accountId = ""; opportunityId = ""; stage = 0; onSaved()
                        } catch (e: Exception) { error = e.message ?: "ثبت پیگیری ناموفق بود." }
                        finally { busy = false }
                    }
                }, enabled = !busy && account != null && nextAction.length >= 3 && nextAtValid && !organizationId.isNullOrBlank()) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی و ثبت") }
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        }
    }
}

@Composable
private fun NativeAlfaEvidenceCreateForm(
    records: JSONArray, accounts: JSONArray, opportunities: JSONArray,
    api: ApiClient, organizationId: String?, onSaved: () -> Unit
) {
    val draftFormKey = "native-workflow:alfa-evidence"
    val clearDraft = rememberNativeWorkflowDraftClearer(draftFormKey)
    val values = rememberNativeWorkflowDraftValues(draftFormKey)
    val scope = rememberCoroutineScope()
    val hasDraft = nativeWorkflowDraftExists(draftFormKey)
    var stage by rememberNativeWorkflowDraftStage(draftFormKey, hasDraft)
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    var accountId by remember { mutableStateOf("") }
    var opportunityId by remember { mutableStateOf("") }
    val accountRows = (0 until accounts.length()).mapNotNull { accounts.optJSONObject(it) }
    val opportunityRows = (0 until opportunities.length()).mapNotNull { opportunities.optJSONObject(it) }
    val account = accountRows.firstOrNull { it.optString("id") == accountId }
    val title = values["title"].orEmpty().trim()
    val url = values["source_url"].orEmpty().trim()
    val ref = values["document_reference"].orEmpty().trim()
    val kind = values["evidence_type"] ?: "other"
    val status = values["verification_status"] ?: "unverified"
    val date = values["evidence_date"].orEmpty().trim()
    val dateOk = date.isBlank() || nativeJalaliDateOrNull(date) != null
    val summary = values["evidence_summary"].orEmpty().trim()
    val observedQuantity = values["observed_quantity"].orEmpty().trim()
    val observedValue = values["observed_value"].orEmpty().trim()
    val numericValid = listOf(observedQuantity, observedValue).all { it.isBlank() || it.toDoubleOrNull()?.let { n -> n >= 0 } == true }
    val duplicate = (0 until records.length()).mapNotNull { records.optJSONObject(it) }.any {
        it.optString("account_id") == accountId && it.optString("title").equals(title, true) && title.isNotBlank()
    }
    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "workspace-card-11", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("ثبت سند و شواهد", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            if (stage == 0) {
                NativeWorkflowDraftResumeButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-68", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), draftFormKey, hasDraft) { stage = it }
                Text("اسناد ثبت‌شده: " + records.length())
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-69", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-60", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values.clear(); clearDraft(); values["evidence_type"] = "other"; values["verification_status"] = "unverified"; accountId = ""; opportunityId = ""; error = ""; stage = 1 }) { Text("＋ مدرک جدید") }
            } else if (stage == 1) {
                LazyRow(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                    items(accountRows, key = { it.optString("id") }) { item ->
                        val id = item.optString("id")
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-70", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-61", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { accountId = id; opportunityId = "" }) { Text(if (accountId == id) "✓ " + item.optString("account_name") else item.optString("account_name")) }
                    }
                }
                if (account != null) {
                    LazyRow(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                        items(opportunityRows.filter { it.optString("account_id") == accountId }, key = { it.optString("id") }) { item ->
                            val id = item.optString("id")
                            TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-71", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-62", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { opportunityId = if (opportunityId == id) "" else id }) { Text(if (opportunityId == id) "✓ " + item.optString("title") else item.optString("title")) }
                        }
                    }
                }
                OutlinedTextField(value = title, onValueChange = { values["title"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("عنوان مدرک *") })
                LazyRow(horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                    items(listOf("purchase_order", "invoice", "tender_notice", "contract_award", "supplier_record", "product_catalog", "website", "public_statement", "other")) { v ->
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-72", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-63", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values["evidence_type"] = v }) { Text(if (kind == v) "✓ " + v else v) }
                    }
                }
                OutlinedTextField(value = url, onValueChange = { values["source_url"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("پیوند منبع") })
                OutlinedTextField(value = ref, onValueChange = { values["document_reference"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("شناسه سند / محل نگهداری") })
                OutlinedTextField(value = date, onValueChange = { values["evidence_date"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("تاریخ مدرک شمسی YYYY/MM/DD") })
                OutlinedTextField(value = values["observed_products"].orEmpty(), onValueChange = { values["observed_products"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("محصولات مشاهده‌شده") })
                OutlinedTextField(value = values["observed_supplier"].orEmpty(), onValueChange = { values["observed_supplier"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("تأمین‌کننده مشاهده‌شده") })
                OutlinedTextField(value = values["observed_quantity"].orEmpty(), onValueChange = { values["observed_quantity"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("مقدار مشاهده‌شده") })
                OutlinedTextField(value = values["observed_value"].orEmpty(), onValueChange = { values["observed_value"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("ارزش مشاهده‌شده (تومان)") })
                OutlinedTextField(value = summary, onValueChange = { values["evidence_summary"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("خلاصه و مبنای بررسی") })
                LazyRow(horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                    items(listOf("unverified", "partially_verified", "verified", "rejected")) { v ->
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-73", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-64", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values["verification_status"] = v }) { Text(if (status == v) "✓ " + v else v) }
                    }
                }
                if (account == null) Text("انتخاب سازمان الزامی است.", color = MaterialTheme.colorScheme.error)
                if (url.isBlank() && ref.isBlank()) Text("پیوند منبع یا شناسه سند الزامی است.", color = MaterialTheme.colorScheme.error)
                if (!dateOk) Text("تاریخ مدرک معتبر نیست.", color = MaterialTheme.colorScheme.error)
                if (!numericValid) Text("مقدار و ارزش مشاهده‌شده باید عددی غیرمنفی باشند.", color = MaterialTheme.colorScheme.error)
                if (status == "verified" && summary.isBlank()) Text("برای تأیید، مبنای بررسی را شرح دهید.", color = MaterialTheme.colorScheme.error)
                if (duplicate) Text("مدرک مشابه در رکوردهای بارگذاری‌شده وجود دارد.", color = MaterialTheme.colorScheme.error)
                if (organizationId.isNullOrBlank()) Text("شناسه سازمان در نشست موجود نیست.", color = MaterialTheme.colorScheme.error)
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-74", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-65", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 0 }) { Text("انصراف") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-75", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-66", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 2 }, enabled = title.length >= 2 && account != null && !organizationId.isNullOrBlank() && (url.isNotBlank() || ref.isNotBlank()) && dateOk && numericValid && (status != "verified" || summary.isNotBlank()) && !duplicate) { Text("پیش‌نمایش") }
                }
            } else {
                Text("پیش‌نمایش نهایی؛ هنوز چیزی ثبت نشده است.", fontWeight = FontWeight.SemiBold)
                Text("سازمان: " + account?.optString("account_name").orEmpty() + " • عنوان: " + title)
                Text("نوع: " + kind + " • وضعیت: " + status)
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-76", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-67", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 1 }, enabled = !busy) { Text("اصلاح") }
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-77", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-68", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    busy = true
                    error = ""
                    val payload = JSONObject().put("organization_id", organizationId).put("account_id", accountId).put("evidence_type", kind).put("title", title).put("currency", "TOMAN").put("verification_status", status)
                    if (opportunityId.isNotBlank()) payload.put("opportunity_id", opportunityId)
                    listOf("source_url", "document_reference", "observed_products", "observed_supplier", "evidence_summary").forEach { key -> values[key]?.trim()?.takeIf { it.isNotBlank() }?.let { payload.put(key, it) } }
                    date.takeIf { it.isNotBlank() }?.let { payload.put("evidence_date", nativeJalaliDateOrNull(it)?.toString() ?: throw IllegalArgumentException("تاریخ شمسی مدرک معتبر نیست.")) }
                    observedQuantity.toDoubleOrNull()?.let { payload.put("observed_quantity", it) }
                    observedValue.toDoubleOrNull()?.let { payload.put("observed_value", it) }
                    scope.launch {
                        try {
                            val result = api.write("alfa.evidence", "alfa_evidence", "insert", payload)
                            val saved = result.optJSONObject("data") ?: result.optJSONArray("data")?.optJSONObject(0) ?: throw IllegalStateException("پاسخ ثبت فاقد رکورد است.")
                            val id = saved.optString("id")
                            if (id.isBlank()) throw IllegalStateException("شناسه مدرک دریافت نشد.")
                            val reread = api.readPage("alfa.evidence", "alfa_evidence", 5, JSONObject().put("id", id))
                            val rows = reread.optJSONArray("rows") ?: JSONArray()
                            if ((0 until rows.length()).mapNotNull { rows.optJSONObject(it) }.none { it.optString("id") == id && it.optString("account_id") == accountId }) throw IllegalStateException("بازخوانی مدرک و ارتباط سازمانی تأیید نشد.")
                            values.clear(); clearDraft(); accountId = ""; opportunityId = ""; stage = 0; onSaved()
                        } catch (e: Exception) { error = e.message ?: "ثبت مدرک ناموفق بود." }
                        finally { busy = false }
                    }
                }, enabled = !busy && account != null && !organizationId.isNullOrBlank() && !duplicate) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی و ثبت") }
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        }
    }
}

@Composable
private fun NativeGrowthFinanceCreateForm(
    records: JSONArray,
    api: ApiClient,
    organizationId: String?,
    onSaved: () -> Unit
) {
    val draftFormKey = "native-workflow:growth-finance"
    val clearDraft = rememberNativeWorkflowDraftClearer(draftFormKey)
    val values = rememberNativeWorkflowDraftValues(draftFormKey)
    val scope = rememberCoroutineScope()
    val hasDraft = nativeWorkflowDraftExists(draftFormKey)
    var stage by rememberNativeWorkflowDraftStage(draftFormKey, hasDraft)
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    val type = values["entry_type"] ?: "expense"
    val amount = values["amount"].orEmpty().trim().toDoubleOrNull()
    val date = values["entry_date"].orEmpty().trim()
    val dateValid = date.isNotBlank() && nativeJalaliDateOrNull(date) != null
    val category = values["category"].orEmpty().trim()
    val currency = values["currency"].orEmpty().trim().ifBlank { "TOMAN" }
    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "workspace-card-12", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("ثبت جریان مالی", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            if (stage == 0) {
                NativeWorkflowDraftResumeButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-78", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), draftFormKey, hasDraft) { stage = it }
                Text("تراکنش‌های ثبت‌شده: " + records.length())
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-79", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-69", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values.clear(); clearDraft(); values["entry_type"] = "expense"; values["currency"] = "TOMAN"; values["entry_date"] = nativeTodayJalali(); error = ""; stage = 1 }) { Text("＋ ثبت درآمد / هزینه") }
            } else if (stage == 1) {
                LazyRow(horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                    items(listOf("income", "expense", "saving", "debt_payment")) { option ->
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-80", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-70", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values["entry_type"] = option }) { Text(if (type == option) "✓ " + option else option) }
                    }
                }
                OutlinedTextField(value = category, onValueChange = { values["category"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("دسته‌بندی *") })
                OutlinedTextField(value = values["amount"].orEmpty(), onValueChange = { values["amount"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("مبلغ مثبت *") })
                OutlinedTextField(value = currency, onValueChange = { values["currency"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("واحد پول *") })
                OutlinedTextField(value = date, onValueChange = { values["entry_date"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("تاریخ شمسی YYYY/MM/DD *") })
                OutlinedTextField(value = values["description"].orEmpty(), onValueChange = { values["description"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("شرح / توضیح") })
                if (amount == null || amount <= 0) Text("مبلغ باید عددی بزرگ‌تر از صفر باشد.", color = MaterialTheme.colorScheme.error)
                if (category.length < 2) Text("دسته‌بندی الزامی است.", color = MaterialTheme.colorScheme.error)
                if (!dateValid) Text("تاریخ معتبر الزامی است.", color = MaterialTheme.colorScheme.error)
                if (currency.isBlank()) Text("واحد پول الزامی است.", color = MaterialTheme.colorScheme.error)
                if (organizationId.isNullOrBlank()) Text("شناسه سازمان در نشست موجود نیست.", color = MaterialTheme.colorScheme.error)
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-81", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-71", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 0 }) { Text("انصراف") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-82", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-72", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 2 }, enabled = amount != null && amount > 0 && category.length >= 2 && dateValid && currency.isNotBlank() && !organizationId.isNullOrBlank()) { Text("پیش‌نمایش") }
                }
            } else {
                Text("پیش‌نمایش نهایی؛ هنوز چیزی ثبت نشده است.", fontWeight = FontWeight.SemiBold)
                Text("نوع: " + type + " • مبلغ: " + amount + " " + currency)
                Text("دسته: " + category + " • تاریخ: " + date)
                Text(values["description"].orEmpty())
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-83", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-73", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 1 }, enabled = !busy) { Text("اصلاح") }
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-84", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-74", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    busy = true
                    error = ""
                    scope.launch {
                        try {
                            val session = api.validSession()
                            val payload = JSONObject().put("organization_id", organizationId).put("user_id", session.userId)
                                .put("entry_date", nativeJalaliDateOrNull(date)?.toString() ?: throw IllegalArgumentException("تاریخ شمسی ثبت مالی معتبر نیست.")).put("entry_type", type).put("category", category)
                                .put("amount", amount).put("currency", currency)
                            values["description"]?.trim()?.takeIf { it.isNotBlank() }?.let { payload.put("description", it) }
                            val result = api.write("growth.finance", "growth_finance_entries", "insert", payload)
                            val saved = result.optJSONObject("data") ?: result.optJSONArray("data")?.optJSONObject(0) ?: throw IllegalStateException("پاسخ ثبت فاقد رکورد است.")
                            val id = saved.optString("id")
                            if (id.isBlank()) throw IllegalStateException("شناسه تراکنش دریافت نشد.")
                            val reread = api.readPage("growth.finance", "growth_finance_entries", 5, JSONObject().put("id", id))
                            val rows = reread.optJSONArray("rows") ?: JSONArray()
                            if ((0 until rows.length()).mapNotNull { rows.optJSONObject(it) }.none { it.optString("id") == id && it.optString("user_id") == session.userId }) throw IllegalStateException("بازخوانی تراکنش و مالکیت آن تأیید نشد.")
                            values.clear(); clearDraft(); stage = 0; onSaved()
                        } catch (e: Exception) { error = e.message ?: "ثبت تراکنش ناموفق بود." }
                        finally { busy = false }
                    }
                }, enabled = !busy && amount != null && amount > 0 && category.length >= 2 && dateValid && !organizationId.isNullOrBlank()) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی و ثبت") }
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        }
    }
}

@Composable
private fun NativeGrowthFitnessCreateForm(
    records: JSONArray, api: ApiClient, organizationId: String?, onSaved: () -> Unit
) {
    val draftFormKey = "native-workflow:growth-fitness"
    val clearDraft = rememberNativeWorkflowDraftClearer(draftFormKey)
    val values = rememberNativeWorkflowDraftValues(draftFormKey)
    val scope = rememberCoroutineScope()
    val hasDraft = nativeWorkflowDraftExists(draftFormKey)
    var stage by rememberNativeWorkflowDraftStage(draftFormKey, hasDraft)
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    val type = values["workout_type"].orEmpty().trim()
    val date = values["workout_date"].orEmpty().trim()
    val dateValid = date.isNotBlank() && nativeJalaliDateOrNull(date) != null
    val duration = values["duration_minutes"].orEmpty().trim()
    val durationValid = duration.isBlank() || duration.toIntOrNull()?.let { it > 0 } == true
    val intensity = values["intensity"].orEmpty()
    val exercises = values["exercises"].orEmpty().lines().map { it.trim() }.filter { it.isNotBlank() }
    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "workspace-card-13", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("ثبت جلسه تمرین", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            if (stage == 0) {
                NativeWorkflowDraftResumeButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-85", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), draftFormKey, hasDraft) { stage = it }
                Text("جلسه‌های ثبت‌شده: " + records.length())
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-86", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-75", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values.clear(); clearDraft(); values["workout_date"] = nativeTodayJalali(); error = ""; stage = 1 }) { Text("＋ ثبت جلسه جدید") }
            } else if (stage == 1) {
                OutlinedTextField(value = type, onValueChange = { values["workout_type"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("نوع تمرین *") })
                OutlinedTextField(value = date, onValueChange = { values["workout_date"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("تاریخ شمسی YYYY/MM/DD *") })
                OutlinedTextField(value = duration, onValueChange = { values["duration_minutes"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("مدت (دقیقه)") })
                LazyRow(horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                    items(listOf("light", "moderate", "high")) { option ->
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-87", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-76", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values["intensity"] = option }) { Text(if (intensity == option) "✓ " + option else option) }
                    }
                }
                OutlinedTextField(value = values["exercises"].orEmpty(), onValueChange = { values["exercises"] = it }, modifier = Modifier.fillMaxWidth(), minLines = 3, label = { Text("حرکات انجام‌شده؛ هر حرکت در یک خط") })
                OutlinedTextField(value = values["result_text"].orEmpty(), onValueChange = { values["result_text"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("نتیجه واقعی جلسه") })
                OutlinedTextField(value = values["notes"].orEmpty(), onValueChange = { values["notes"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("یادداشت‌ها") })
                if (type.length < 2) Text("نوع تمرین الزامی است.", color = MaterialTheme.colorScheme.error)
                if (!dateValid || !durationValid) Text("تاریخ یا مدت تمرین معتبر نیست.", color = MaterialTheme.colorScheme.error)
                if (organizationId.isNullOrBlank()) Text("شناسه سازمان در نشست موجود نیست.", color = MaterialTheme.colorScheme.error)
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-88", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-77", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 0 }) { Text("انصراف") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-89", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-78", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 2 }, enabled = type.length >= 2 && dateValid && durationValid && !organizationId.isNullOrBlank()) { Text("پیش‌نمایش") }
                }
            } else {
                Text("پیش‌نمایش نهایی؛ هنوز چیزی ثبت نشده است.", fontWeight = FontWeight.SemiBold)
                Text("تمرین: " + type + " • تاریخ: " + date + " • مدت: " + duration)
                Text("شدت: " + intensity + " • حرکات: " + exercises.size)
                Text(values["result_text"].orEmpty())
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-90", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-79", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 1 }, enabled = !busy) { Text("اصلاح") }
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-91", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-80", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    busy = true
                    error = ""
                    scope.launch {
                        try {
                            val session = api.validSession()
                            val payload = JSONObject().put("organization_id", organizationId).put("user_id", session.userId)
                                .put("workout_date", nativeJalaliDateOrNull(date)?.toString() ?: throw IllegalArgumentException("تاریخ شمسی تمرین معتبر نیست.")).put("workout_type", type)
                                .put("exercises", JSONArray(exercises))
                            duration.toIntOrNull()?.let { payload.put("duration_minutes", it) }
                            intensity.takeIf { it.isNotBlank() }?.let { payload.put("intensity", it) }
                            listOf("result_text", "notes").forEach { key -> values[key]?.trim()?.takeIf { it.isNotBlank() }?.let { payload.put(key, it) } }
                            val result = api.write("growth.fitness", "growth_workouts", "insert", payload)
                            val saved = result.optJSONObject("data") ?: result.optJSONArray("data")?.optJSONObject(0) ?: throw IllegalStateException("پاسخ ثبت فاقد رکورد است.")
                            val id = saved.optString("id")
                            if (id.isBlank()) throw IllegalStateException("شناسه جلسه تمرین دریافت نشد.")
                            val reread = api.readPage("growth.fitness", "growth_workouts", 5, JSONObject().put("id", id))
                            val rows = reread.optJSONArray("rows") ?: JSONArray()
                            if ((0 until rows.length()).mapNotNull { rows.optJSONObject(it) }.none { it.optString("id") == id && it.optString("user_id") == session.userId }) throw IllegalStateException("بازخوانی جلسه و مالکیت آن تأیید نشد.")
                            values.clear(); clearDraft(); stage = 0; onSaved()
                        } catch (e: Exception) { error = e.message ?: "ثبت جلسه تمرین ناموفق بود." }
                        finally { busy = false }
                    }
                }, enabled = !busy && type.length >= 2 && dateValid && durationValid && !organizationId.isNullOrBlank()) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی و ثبت") }
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        }
    }
}

@Composable
private fun NativeGrowthHabitsCreateForm(
    records: JSONArray, api: ApiClient, organizationId: String?, onSaved: () -> Unit
) {
    val draftFormKey = "native-workflow:growth-habits"
    val clearDraft = rememberNativeWorkflowDraftClearer(draftFormKey)
    val values = rememberNativeWorkflowDraftValues(draftFormKey)
    val scope = rememberCoroutineScope()
    val hasDraft = nativeWorkflowDraftExists(draftFormKey)
    var stage by rememberNativeWorkflowDraftStage(draftFormKey, hasDraft)
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    val name = values["name"].orEmpty().trim()
    val target = values["target_per_week"].orEmpty().ifBlank { "7" }.toIntOrNull()
    val start = values["starts_on"].orEmpty().trim()
    val end = values["ends_on"].orEmpty().trim()
    val startDate = nativeJalaliDateOrNull(start)
    val endDate = if (end.isBlank()) null else nativeJalaliDateOrNull(end)
    val datesValid = startDate != null && (end.isBlank() || (endDate != null && !endDate.isBefore(startDate)))
    val duplicate = (0 until records.length()).mapNotNull { records.optJSONObject(it) }.any { it.optString("name").equals(name, true) && it.optBoolean("is_active", true) && name.isNotBlank() }
    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "workspace-card-14", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("مدیریت عادت‌ها", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            if (stage == 0) {
                NativeWorkflowDraftResumeButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-92", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), draftFormKey, hasDraft) { stage = it }
                Text("عادت‌های ثبت‌شده: " + records.length())
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-93", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-81", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values.clear(); clearDraft(); values["target_per_week"] = "7"; values["starts_on"] = nativeTodayJalali(); error = ""; stage = 1 }) { Text("＋ تعریف عادت جدید") }
            } else if (stage == 1) {
                OutlinedTextField(value = name, onValueChange = { values["name"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("نام عادت *") })
                OutlinedTextField(value = values["category"].orEmpty(), onValueChange = { values["category"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("دسته‌بندی") })
                OutlinedTextField(value = values["target_per_week"].orEmpty(), onValueChange = { values["target_per_week"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("هدف دفعات در هفته (۱ تا ۷)") })
                OutlinedTextField(value = start, onValueChange = { values["starts_on"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("شروع شمسی YYYY/MM/DD *") })
                OutlinedTextField(value = end, onValueChange = { values["ends_on"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("پایان شمسی YYYY/MM/DD (اختیاری)") })
                OutlinedTextField(value = values["notes"].orEmpty(), onValueChange = { values["notes"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("محرک، زمان یا معیار انجام") })
                if (name.length < 2) Text("نام عادت الزامی است.", color = MaterialTheme.colorScheme.error)
                if (target == null || target !in 1..7) Text("هدف هفتگی باید بین ۱ تا ۷ باشد.", color = MaterialTheme.colorScheme.error)
                if (!datesValid) Text("بازه تاریخ معتبر نیست؛ پایان نباید قبل از شروع باشد.", color = MaterialTheme.colorScheme.error)
                if (duplicate) Text("عادت فعالی با همین نام وجود دارد.", color = MaterialTheme.colorScheme.error)
                if (organizationId.isNullOrBlank()) Text("شناسه سازمان در نشست موجود نیست.", color = MaterialTheme.colorScheme.error)
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-94", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-82", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 0 }) { Text("انصراف") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-95", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-83", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 2 }, enabled = name.length >= 2 && target != null && target in 1..7 && datesValid && !duplicate && !organizationId.isNullOrBlank()) { Text("پیش‌نمایش") }
                }
            } else {
                Text("پیش‌نمایش نهایی؛ هنوز چیزی ثبت نشده است.", fontWeight = FontWeight.SemiBold)
                Text("عادت: " + name + " • هدف هفتگی: " + target)
                Text("شروع: " + start + " • پایان: " + end)
                Text(values["notes"].orEmpty())
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-96", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-84", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 1 }, enabled = !busy) { Text("اصلاح") }
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-97", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-85", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    busy = true
                    error = ""
                    scope.launch {
                        try {
                            val session = api.validSession()
                            val payload = JSONObject().put("organization_id", organizationId).put("user_id", session.userId)
                                .put("name", name).put("target_per_week", target).put("starts_on", nativeJalaliDateOrNull(start)?.toString() ?: throw IllegalArgumentException("تاریخ شمسی شروع عادت معتبر نیست."))
                                .put("is_active", true)
                            listOf("category", "notes").forEach { key -> values[key]?.trim()?.takeIf { it.isNotBlank() }?.let { payload.put(key, it) } }
                            if (end.isNotBlank()) payload.put("ends_on", nativeJalaliDateOrNull(end)?.toString() ?: throw IllegalArgumentException("تاریخ شمسی پایان عادت معتبر نیست."))
                            val result = api.write("growth.habits", "growth_habits", "insert", payload)
                            val saved = result.optJSONObject("data") ?: result.optJSONArray("data")?.optJSONObject(0) ?: throw IllegalStateException("پاسخ ثبت فاقد رکورد است.")
                            val id = saved.optString("id")
                            if (id.isBlank()) throw IllegalStateException("شناسه عادت دریافت نشد.")
                            val reread = api.readPage("growth.habits", "growth_habits", 5, JSONObject().put("id", id))
                            val rows = reread.optJSONArray("rows") ?: JSONArray()
                            if ((0 until rows.length()).mapNotNull { rows.optJSONObject(it) }.none { it.optString("id") == id && it.optString("user_id") == session.userId }) throw IllegalStateException("بازخوانی عادت و مالکیت آن تأیید نشد.")
                            values.clear(); clearDraft(); stage = 0; onSaved()
                        } catch (e: Exception) { error = e.message ?: "ثبت عادت ناموفق بود." }
                        finally { busy = false }
                    }
                }, enabled = !busy && name.length >= 2 && target != null && target in 1..7 && datesValid && !duplicate && !organizationId.isNullOrBlank()) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی و ثبت") }
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        }
    }
}

@Composable
private fun NativeGrowthHealthCreateForm(
    records: JSONArray, api: ApiClient, organizationId: String?, onSaved: () -> Unit
) {
    val draftFormKey = "native-workflow:growth-health"
    val clearDraft = rememberNativeWorkflowDraftClearer(draftFormKey)
    val values = rememberNativeWorkflowDraftValues(draftFormKey)
    val scope = rememberCoroutineScope()
    val hasDraft = nativeWorkflowDraftExists(draftFormKey)
    var stage by rememberNativeWorkflowDraftStage(draftFormKey, hasDraft)
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    val date = values["log_date"].orEmpty().trim()
    val dateValid = date.isNotBlank() && nativeJalaliDateOrNull(date) != null
    val energy = values["energy_score"].orEmpty().trim()
    val sleep = values["sleep_hours"].orEmpty().trim()
    val water = values["water_ml"].orEmpty().trim()
    val energyValue = if (energy.isBlank()) null else energy.toIntOrNull()
    val sleepValue = if (sleep.isBlank()) null else sleep.toDoubleOrNull()
    val waterValue = if (water.isBlank()) null else water.toIntOrNull()
    val numbersValid = (energy.isBlank() || (energyValue != null && energyValue in 1..10)) &&
        (sleep.isBlank() || (sleepValue != null && sleepValue in 0.0..24.0)) &&
        (water.isBlank() || (waterValue != null && waterValue in 0..20000))
    val checkinsValid = listOf("morning_mobility_done", "exercise_done").all { values[it] == "true" || values[it] == "false" }
    val existing = (0 until records.length()).mapNotNull { records.optJSONObject(it) }.firstOrNull { it.optString("log_date") == nativeJalaliDateOrNull(date)?.toString() }
    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "workspace-card-15", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("ثبت روزانه انرژی و سلامت", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            if (stage == 0) {
                NativeWorkflowDraftResumeButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-98", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), draftFormKey, hasDraft) { stage = it }
                Text("گزارش‌های روزانه ثبت‌شده: " + records.length())
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-99", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-86", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values.clear(); clearDraft(); values["log_date"] = nativeTodayJalali(); values["morning_mobility_done"] = ""; values["exercise_done"] = ""; error = ""; stage = 1 }) { Text("＋ گزارش امروز") }
            } else if (stage == 1) {
                OutlinedTextField(value = date, onValueChange = { values["log_date"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("تاریخ شمسی YYYY/MM/DD *") })
                OutlinedTextField(value = energy, onValueChange = { values["energy_score"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("امتیاز انرژی (۱ تا ۱۰)") })
                OutlinedTextField(value = sleep, onValueChange = { values["sleep_hours"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("مدت خواب (ساعت، ۰ تا ۲۴)") })
                OutlinedTextField(value = water, onValueChange = { values["water_ml"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("آب مصرفی (میلی‌لیتر)") })
                listOf("morning_mobility_done" to "تحرک صبحگاهی", "exercise_done" to "تمرین").forEach { (key, label) ->
                    Text(label, fontWeight = FontWeight.SemiBold)
                    LazyRow(horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                        items(listOf("" to "ثبت نشده", "true" to "انجام شد", "false" to "انجام نشد")) { option ->
                            TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-100", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-87", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values[key] = option.first }) {
                                Text((if (values[key] == option.first) "✓ " else "") + option.second)
                            }
                        }
                    }
                }
                OutlinedTextField(value = values["notes"].orEmpty(), onValueChange = { values["notes"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("یادداشت عوامل مؤثر") })
                if (!dateValid) Text("تاریخ معتبر الزامی است.", color = MaterialTheme.colorScheme.error)
                if (!numbersValid) Text("مقادیر انرژی، خواب یا آب خارج از محدوده مجاز است.", color = MaterialTheme.colorScheme.error)
                if (!checkinsValid) Text("وضعیت تحرک صبحگاهی و تمرین را صریحاً انجام شد یا انجام نشد انتخاب کنید.", color = MaterialTheme.colorScheme.error)
                if (existing != null) Text("برای این روز گزارشی از قبل ثبت شده است؛ برای جلوگیری از بازنویسی، ثبت جدید قفل شد.", color = MaterialTheme.colorScheme.error)
                if (organizationId.isNullOrBlank()) Text("شناسه سازمان در نشست موجود نیست.", color = MaterialTheme.colorScheme.error)
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-101", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-88", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 0 }) { Text("انصراف") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-102", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-89", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 2 }, enabled = dateValid && numbersValid && checkinsValid && existing == null && !organizationId.isNullOrBlank()) { Text("پیش‌نمایش") }
                }
            } else {
                Text("پیش‌نمایش نهایی؛ هنوز چیزی ثبت نشده است.", fontWeight = FontWeight.SemiBold)
                Text("تاریخ: " + date + " • انرژی: " + energy + " • خواب: " + sleep + " • آب: " + water)
                Text("تحرک صبحگاهی: " + (if (values["morning_mobility_done"] == "true") "انجام شد" else "انجام نشد") + " • تمرین: " + (if (values["exercise_done"] == "true") "انجام شد" else "انجام نشد"))
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-103", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-90", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 1 }, enabled = !busy) { Text("اصلاح") }
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-104", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-91", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    busy = true
                    error = ""
                    scope.launch {
                        try {
                            val session = api.validSession()
                            val payload = JSONObject().put("organization_id", organizationId).put("user_id", session.userId)
                                .put("log_date", nativeJalaliDateOrNull(date)?.toString() ?: throw IllegalArgumentException("تاریخ شمسی گزارش سلامت معتبر نیست."))
                                .put("morning_mobility_done", values["morning_mobility_done"] == "true")
                                .put("exercise_done", values["exercise_done"] == "true")
                            energyValue?.let { payload.put("energy_score", it) }
                            sleepValue?.let { payload.put("sleep_hours", it) }
                            waterValue?.let { payload.put("water_ml", it) }
                            values["notes"]?.trim()?.takeIf { it.isNotBlank() }?.let { payload.put("notes", it) }
                            val result = api.write("growth.health", "growth_health_logs", "insert", payload)
                            val saved = result.optJSONObject("data") ?: result.optJSONArray("data")?.optJSONObject(0) ?: throw IllegalStateException("پاسخ ثبت فاقد رکورد است.")
                            val id = saved.optString("id")
                            if (id.isBlank()) throw IllegalStateException("شناسه گزارش روزانه دریافت نشد.")
                            val reread = api.readPage("growth.health", "growth_health_logs", 5, JSONObject().put("id", id))
                            val rows = reread.optJSONArray("rows") ?: JSONArray()
                            if ((0 until rows.length()).mapNotNull { rows.optJSONObject(it) }.none { it.optString("id") == id && it.optString("user_id") == session.userId && it.optString("log_date") == date }) throw IllegalStateException("بازخوانی گزارش روزانه و مالکیت آن تأیید نشد.")
                            values.clear(); clearDraft(); stage = 0; onSaved()
                        } catch (e: Exception) { error = e.message ?: "ثبت گزارش روزانه ناموفق بود." }
                        finally { busy = false }
                    }
                }, enabled = !busy && dateValid && numbersValid && checkinsValid && existing == null && !organizationId.isNullOrBlank()) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی و ثبت") }
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        }
    }
}

@Composable
private fun NativeGrowthRoutineCreateForm(
    records: JSONArray, api: ApiClient, organizationId: String?, onSaved: () -> Unit
) {
    val draftFormKey = "native-workflow:growth-routine"
    val clearDraft = rememberNativeWorkflowDraftClearer(draftFormKey)
    val values = rememberNativeWorkflowDraftValues(draftFormKey)
    val scope = rememberCoroutineScope()
    val hasDraft = nativeWorkflowDraftExists(draftFormKey)
    var stage by rememberNativeWorkflowDraftStage(draftFormKey, hasDraft)
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    val title = values["title"].orEmpty().trim()
    val date = values["task_date"].orEmpty().trim()
    val dateValid = date.isNotBlank() && nativeJalaliDateOrNull(date) != null
    val sort = values["sort_order"].orEmpty().ifBlank { "0" }.toIntOrNull()
    val duplicate = (0 until records.length()).mapNotNull { records.optJSONObject(it) }.any {
        it.optString("task_date") == nativeJalaliDateOrNull(date)?.toString() && it.optString("title").equals(title, true) && title.isNotBlank()
    }
    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "workspace-card-16", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("برنامه روزانه و وظایف", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            if (stage == 0) {
                NativeWorkflowDraftResumeButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-105", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), draftFormKey, hasDraft) { stage = it }
                Text("وظایف ثبت‌شده: " + records.length())
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-106", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-92", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values.clear(); clearDraft(); values["task_date"] = nativeTodayJalali(); values["sort_order"] = "0"; error = ""; stage = 1 }) { Text("＋ افزودن وظیفه") }
            } else if (stage == 1) {
                OutlinedTextField(value = title, onValueChange = { values["title"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("عنوان وظیفه *") })
                OutlinedTextField(value = date, onValueChange = { values["task_date"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("تاریخ شمسی YYYY/MM/DD *") })
                OutlinedTextField(value = values["description"].orEmpty(), onValueChange = { values["description"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("شرح وظیفه") })
                OutlinedTextField(value = values["category"].orEmpty(), onValueChange = { values["category"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("دسته‌بندی") })
                OutlinedTextField(value = values["sort_order"].orEmpty(), onValueChange = { values["sort_order"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("ترتیب نمایش (عدد صحیح صفر یا بیشتر)") })
                if (title.length < 2) Text("عنوان وظیفه الزامی است.", color = MaterialTheme.colorScheme.error)
                if (!dateValid) Text("تاریخ معتبر الزامی است.", color = MaterialTheme.colorScheme.error)
                if (sort == null || sort < 0) Text("ترتیب نمایش باید عدد صحیح غیرمنفی باشد.", color = MaterialTheme.colorScheme.error)
                if (duplicate) Text("وظیفه‌ای با همین عنوان برای این روز در داده‌های بارگذاری‌شده وجود دارد.", color = MaterialTheme.colorScheme.error)
                if (organizationId.isNullOrBlank()) Text("شناسه سازمان در نشست موجود نیست.", color = MaterialTheme.colorScheme.error)
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-107", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-93", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 0 }) { Text("انصراف") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-108", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-94", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 2 }, enabled = title.length >= 2 && dateValid && sort != null && sort >= 0 && !duplicate && !organizationId.isNullOrBlank()) { Text("پیش‌نمایش") }
                }
            } else {
                Text("پیش‌نمایش نهایی؛ هنوز چیزی ثبت نشده است.", fontWeight = FontWeight.SemiBold)
                Text("وظیفه: " + title + " • تاریخ: " + date + " • ترتیب: " + sort)
                Text(values["description"].orEmpty())
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-109", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-95", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 1 }, enabled = !busy) { Text("اصلاح") }
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-110", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-96", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    busy = true
                    error = ""
                    scope.launch {
                        try {
                            val session = api.validSession()
                            val payload = JSONObject().put("organization_id", organizationId).put("user_id", session.userId)
                                .put("task_date", nativeJalaliDateOrNull(date)?.toString() ?: throw IllegalArgumentException("تاریخ شمسی وظیفه معتبر نیست.")).put("title", title).put("sort_order", sort)
                                .put("is_completed", false)
                            listOf("description", "category").forEach { key -> values[key]?.trim()?.takeIf { it.isNotBlank() }?.let { payload.put(key, it) } }
                            val result = api.write("growth.routine", "daily_tasks", "insert", payload)
                            val saved = result.optJSONObject("data") ?: result.optJSONArray("data")?.optJSONObject(0) ?: throw IllegalStateException("پاسخ ثبت فاقد رکورد است.")
                            val id = saved.optString("id")
                            if (id.isBlank()) throw IllegalStateException("شناسه وظیفه دریافت نشد.")
                            val reread = api.readPage("growth.routine", "daily_tasks", 5, JSONObject().put("id", id))
                            val rows = reread.optJSONArray("rows") ?: JSONArray()
                            if ((0 until rows.length()).mapNotNull { rows.optJSONObject(it) }.none { it.optString("id") == id && it.optString("user_id") == session.userId }) throw IllegalStateException("بازخوانی وظیفه و مالکیت آن تأیید نشد.")
                            values.clear(); clearDraft(); stage = 0; onSaved()
                        } catch (e: Exception) { error = e.message ?: "ثبت وظیفه ناموفق بود." }
                        finally { busy = false }
                    }
                }, enabled = !busy && title.length >= 2 && dateValid && sort != null && sort >= 0 && !duplicate && !organizationId.isNullOrBlank()) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی و ثبت") }
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        }
    }
}

@Composable
private fun NativeGrowthLearningCreateForm(
    records: JSONArray, api: ApiClient, organizationId: String?, onSaved: () -> Unit
) {
    val draftFormKey = "native-workflow:growth-learning"
    val clearDraft = rememberNativeWorkflowDraftClearer(draftFormKey)
    val values = rememberNativeWorkflowDraftValues(draftFormKey)
    val scope = rememberCoroutineScope()
    val hasDraft = nativeWorkflowDraftExists(draftFormKey)
    var stage by rememberNativeWorkflowDraftStage(draftFormKey, hasDraft)
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    val title = values["title"].orEmpty().trim()
    val skill = values["skill"].orEmpty().trim()
    val expected = values["expected_result"].orEmpty().trim()
    val starts = values["starts_on"].orEmpty().trim()
    val duration = values["duration_days"].orEmpty().trim().toIntOrNull()
    val startsValid = starts.isNotBlank() && nativeJalaliDateOrNull(starts) != null
    val stepTitles = values["step_titles"].orEmpty().lines().map { it.trim() }
    val stepCriteria = values["step_criteria"].orEmpty().lines().map { it.trim() }
    val stepsValid = stepTitles.isNotEmpty() && stepTitles.size == stepCriteria.size && stepTitles.size <= 40 &&
        stepTitles.zip(stepCriteria).all { it.first.length in 2..240 && it.second.length in 3..2000 }
    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "workspace-card-17", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("طراحی مأموریت یادگیری", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            if (stage == 0) {
                NativeWorkflowDraftResumeButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-111", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), draftFormKey, hasDraft) { stage = it }
                Text("مأموریت‌های یادگیری ثبت‌شده: " + records.length())
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-112", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-97", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values.clear(); clearDraft(); values["starts_on"] = nativeTodayJalali(); values["duration_days"] = "30"; error = ""; stage = 1 }) { Text("＋ مأموریت یادگیری جدید") }
            } else if (stage == 1) {
                OutlinedTextField(value = title, onValueChange = { values["title"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("عنوان هدف *") })
                OutlinedTextField(value = skill, onValueChange = { values["skill"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("مهارت *") })
                OutlinedTextField(value = values["current_level"].orEmpty(), onValueChange = { values["current_level"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("سطح فعلی") })
                OutlinedTextField(value = expected, onValueChange = { values["expected_result"] = it }, modifier = Modifier.fillMaxWidth(), minLines = 2, label = { Text("خروجی قابل ارزیابی *") })
                OutlinedTextField(value = starts, onValueChange = { values["starts_on"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("تاریخ شروع شمسی YYYY/MM/DD *") })
                OutlinedTextField(value = values["duration_days"].orEmpty(), onValueChange = { values["duration_days"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("مدت روز (۱ تا ۳۶۵۰) *") })
                OutlinedTextField(value = values["step_titles"].orEmpty(), onValueChange = { values["step_titles"] = it }, modifier = Modifier.fillMaxWidth(), minLines = 3, label = { Text("مراحل؛ هر عنوان در یک خط (حداقل ۱)") })
                OutlinedTextField(value = values["step_criteria"].orEmpty(), onValueChange = { values["step_criteria"] = it }, modifier = Modifier.fillMaxWidth(), minLines = 3, label = { Text("معیار پذیرش هر مرحله؛ به همان ترتیب، هرکدام در یک خط") })
                if (title.length !in 3..180) Text("عنوان باید ۳ تا ۱۸۰ نویسه باشد.", color = MaterialTheme.colorScheme.error)
                if (skill.length !in 2..120) Text("نام مهارت باید ۲ تا ۱۲۰ نویسه باشد.", color = MaterialTheme.colorScheme.error)
                if (expected.length !in 5..3000) Text("خروجی مورد انتظار باید ۵ تا ۳۰۰۰ نویسه باشد.", color = MaterialTheme.colorScheme.error)
                if (!startsValid || duration == null || duration !in 1..3650) Text("تاریخ شروع یا مدت مأموریت معتبر نیست.", color = MaterialTheme.colorScheme.error)
                if (!stepsValid) Text("برای هر مرحله یک معیار پذیرش متناظر وارد کنید؛ تعداد ۱ تا ۴۰ مرحله.", color = MaterialTheme.colorScheme.error)
                if (organizationId.isNullOrBlank()) Text("شناسه سازمان در نشست موجود نیست.", color = MaterialTheme.colorScheme.error)
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-113", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-98", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 0 }) { Text("انصراف") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-114", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-99", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 2 }, enabled = title.length in 3..180 && skill.length in 2..120 && expected.length in 5..3000 && startsValid && duration != null && duration in 1..3650 && stepsValid && !organizationId.isNullOrBlank()) { Text("پیش‌نمایش") }
                }
            } else {
                Text("پیش‌نمایش نهایی؛ مأموریت و مراحل هنوز ثبت نشده‌اند.", fontWeight = FontWeight.SemiBold)
                Text("هدف: " + title + " • مهارت: " + skill)
                Text("شروع: " + starts + " • مدت: " + duration + " روز • مراحل: " + stepTitles.size)
                Text("خروجی: " + expected)
                stepTitles.zip(stepCriteria).forEachIndexed { index, pair -> Text((index + 1).toString() + ". " + pair.first + " — " + pair.second, style = MaterialTheme.typography.bodySmall) }
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-115", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-100", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 1 }, enabled = !busy) { Text("اصلاح") }
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-116", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-101", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    busy = true
                    error = ""
                    val steps = JSONArray()
                    stepTitles.zip(stepCriteria).forEach { pair -> steps.put(JSONObject().put("title", pair.first).put("acceptance_criteria", pair.second)) }
                    scope.launch {
                        try {
                            val result = api.function(JSONObject().put("action", "growth_learning_create_mission")
                                .put("module_key", "growth.learning").put("organization_id", organizationId)
                                .put("title", title).put("skill", skill)
                                .put("current_level", values["current_level"]?.trim()?.takeIf { it.isNotBlank() })
                                .put("expected_result", expected).put("starts_on", nativeJalaliDateOrNull(starts)?.toString() ?: throw IllegalArgumentException("تاریخ شمسی شروع مأموریت معتبر نیست."))
                                .put("duration_days", duration).put("steps", steps).put("confirm_final_write", true))
                            val id = result.optString("mission_id")
                            if (id.isBlank()) throw IllegalStateException("شناسه مأموریت یادگیری از RPC دریافت نشد.")
                            val reread = api.readPage("growth.learning", "growth_learning_missions", 5, JSONObject().put("id", id))
                            val rows = reread.optJSONArray("rows") ?: JSONArray()
                            if ((0 until rows.length()).mapNotNull { rows.optJSONObject(it) }.none { it.optString("id") == id }) throw IllegalStateException("بازخوانی مأموریت یادگیری تأیید نشد.")
                            val stepRead = api.readPage("growth.learning", "growth_learning_mission_steps", 50, JSONObject().put("mission_id", id))
                            val savedSteps = stepRead.optJSONArray("rows") ?: JSONArray()
                            if (savedSteps.length() != stepTitles.size) throw IllegalStateException("تعداد مراحل ذخیره‌شده با پیش‌نمایش برابر نیست.")
                            values.clear(); clearDraft(); stage = 0; onSaved()
                        } catch (e: Exception) { error = e.message ?: "ثبت مأموریت یادگیری ناموفق بود." }
                        finally { busy = false }
                    }
                }, enabled = !busy && title.length in 3..180 && skill.length in 2..120 && expected.length in 5..3000 && startsValid && duration != null && duration in 1..3650 && stepsValid && !organizationId.isNullOrBlank()) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی و ثبت مأموریت") }
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        }
    }
}

@Composable
private fun NativeGrowthHabitLogCreateForm(
    habits: JSONArray, logs: JSONArray, api: ApiClient, organizationId: String?, onSaved: () -> Unit
) {
    val draftFormKey = "native-workflow:growth-habit-log"
    val clearDraft = rememberNativeWorkflowDraftClearer(draftFormKey)
    val values = rememberNativeWorkflowDraftValues(draftFormKey)
    val hasDraft = nativeWorkflowDraftExists(draftFormKey)
    val draftUserId = LocalWorkflowDraftUserId.current
    var habitId by remember(draftFormKey, draftUserId) { mutableStateOf(values["habitId"].orEmpty()) }
    var date by remember(draftFormKey, draftUserId) { mutableStateOf(values["date"] ?: nativeTodayJalali()) }
    var status by remember(draftFormKey, draftUserId) { mutableStateOf(values["status"] ?: "done") }
    var notes by remember(draftFormKey, draftUserId) { mutableStateOf(values["notes"].orEmpty()) }
    var stage by remember(draftFormKey, draftUserId) { mutableIntStateOf(0) }
    LaunchedEffect(habitId, date, status, notes, stage, draftUserId) {
        if (stage > 0 && draftUserId.isNotBlank()) {
            values["habitId"] = habitId
            values["date"] = date
            values["status"] = status
            values["notes"] = notes
        }
    }
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    val habitRows = (0 until habits.length()).mapNotNull { habits.optJSONObject(it) }.filter { it.optBoolean("is_active", true) }
    val selected = habitRows.firstOrNull { it.optString("id") == habitId }
    val dateValid = nativeJalaliDateOrNull(date) != null
    val duplicate = (0 until logs.length()).mapNotNull { logs.optJSONObject(it) }.any { it.optString("habit_id") == habitId && it.optString("log_date") == nativeJalaliDateOrNull(date)?.toString() }
    val scope = rememberCoroutineScope()
    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "workspace-card-18", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("ثبت روزانه عادت", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            if (stage == 0) {
                NativeWorkflowDraftResumeButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-117", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), draftFormKey, hasDraft) { stage = it }
                Text("سوابق انجام عادت: " + logs.length())
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-118", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-102", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values.clear(); clearDraft(); habitId = ""; date = nativeTodayJalali(); status = "done"; notes = ""; error = ""; stage = 1 }) { Text("＋ ثبت وضعیت امروز") }
            } else if (stage == 1) {
                LazyRow(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                    items(habitRows, key = { it.optString("id") }) { item ->
                        val id = item.optString("id")
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-119", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-103", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { habitId = id }) { Text(if (habitId == id) "✓ " + item.optString("name") else item.optString("name")) }
                    }
                }
                OutlinedTextField(value = date, onValueChange = { date = it }, modifier = Modifier.fillMaxWidth(), label = { Text("تاریخ شمسی YYYY/MM/DD") })
                LazyRow(horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                    items(listOf("done", "partial", "skipped")) { option ->
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-120", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-104", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { status = option }) { Text(if (status == option) "✓ " + option else option) }
                    }
                }
                OutlinedTextField(value = notes, onValueChange = { notes = it }, modifier = Modifier.fillMaxWidth(), label = { Text("مانع یا توضیح (اختیاری)") })
                if (selected == null) Text("یک عادت فعال انتخاب کنید.", color = MaterialTheme.colorScheme.error)
                if (!dateValid) Text("تاریخ معتبر نیست.", color = MaterialTheme.colorScheme.error)
                if (duplicate) Text("برای این عادت و روز قبلاً وضعیت ثبت شده است؛ ثبت تکراری قفل شد.", color = MaterialTheme.colorScheme.error)
                if (organizationId.isNullOrBlank()) Text("شناسه سازمان در نشست موجود نیست.", color = MaterialTheme.colorScheme.error)
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-121", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-105", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 0 }) { Text("انصراف") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-122", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-106", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 2 }, enabled = selected != null && dateValid && !duplicate && !organizationId.isNullOrBlank()) { Text("پیش‌نمایش") }
                }
            } else {
                Text("پیش‌نمایش نهایی؛ هنوز چیزی ثبت نشده است.", fontWeight = FontWeight.SemiBold)
                Text("عادت: " + selected?.optString("name").orEmpty() + " • تاریخ: " + date + " • وضعیت: " + status)
                Text(notes)
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-123", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-107", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 1 }, enabled = !busy) { Text("اصلاح") }
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-124", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-108", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    busy = true
                    error = ""
                    scope.launch {
                        try {
                            val session = api.validSession()
                            val payload = JSONObject().put("organization_id", organizationId).put("user_id", session.userId)
                                .put("habit_id", habitId).put("log_date", nativeJalaliDateOrNull(date)?.toString() ?: throw IllegalArgumentException("تاریخ شمسی ثبت عادت معتبر نیست.")).put("status", status)
                            if (notes.isNotBlank()) payload.put("notes", notes.trim())
                            val result = api.write("growth.habits", "growth_habit_logs", "insert", payload)
                            val saved = result.optJSONObject("data") ?: result.optJSONArray("data")?.optJSONObject(0) ?: throw IllegalStateException("پاسخ ثبت فاقد رکورد است.")
                            val id = saved.optString("id")
                            if (id.isBlank()) throw IllegalStateException("شناسه ثبت عادت دریافت نشد.")
                            val reread = api.readPage("growth.habits", "growth_habit_logs", 5, JSONObject().put("id", id))
                            val rows = reread.optJSONArray("rows") ?: JSONArray()
                            if ((0 until rows.length()).mapNotNull { rows.optJSONObject(it) }.none { it.optString("id") == id && it.optString("habit_id") == habitId && it.optString("user_id") == session.userId }) throw IllegalStateException("بازخوانی وضعیت عادت و مالکیت آن تأیید نشد.")
                            stage = 0; values.clear(); clearDraft(); onSaved()
                        } catch (e: Exception) { error = e.message ?: "ثبت وضعیت عادت ناموفق بود." }
                        finally { busy = false }
                    }
                }, enabled = !busy && selected != null && dateValid && !duplicate && !organizationId.isNullOrBlank()) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی و ثبت") }
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        }
    }
}

@Composable
private fun NativeGrowthLearningStepActions(
    steps: JSONArray, api: ApiClient, onSaved: () -> Unit
) {
    val scope = rememberCoroutineScope()
    val draftFormKey = "native-workflow:growth-learning-step-action"
    val draftValues = rememberNativeWorkflowDraftValues(draftFormKey)
    var selectedId by remember(draftFormKey) { mutableStateOf(draftValues["selected_id"].orEmpty()) }
    var selectedAction by remember(draftFormKey) { mutableStateOf(draftValues["selected_action"].orEmpty()) }
    var rejectionReason by remember(draftFormKey) { mutableStateOf(draftValues["rejection_reason"].orEmpty()) }
    LaunchedEffect(selectedId, selectedAction, rejectionReason) {
        draftValues["selected_id"] = selectedId
        draftValues["selected_action"] = selectedAction
        draftValues["rejection_reason"] = rejectionReason
    }
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    val stepRows = (0 until steps.length()).mapNotNull { steps.optJSONObject(it) }
    val selected = stepRows.firstOrNull { it.optString("id") == selectedId }
    val allowedAction = when (selected?.optString("status")) {
        "pending", "rejected" -> "start"
        "in_progress" -> "submit"
        "submitted" -> "review"
        else -> ""
    }
    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "workspace-card-19", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("اجرای مراحل یادگیری", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            Text("مراحل قابل مشاهده: " + stepRows.size)
            stepRows.forEach { step ->
                val id = step.optString("id")
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-125", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-109", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { selectedId = id; selectedAction = ""; rejectionReason = ""; error = "" }) {
                    Text((if (selectedId == id) "✓ " else "") + step.optString("step_order") + ". " + step.optString("title") + " • " + step.optString("status"))
                }
            }
            if (selected != null) {
                Text(selected.optString("acceptance_criteria"), style = MaterialTheme.typography.bodySmall)
                if (allowedAction == "review") {
                    Text("این مرحله برای بازبینی ارسال شده است.")
                    Row(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-126", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-110", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { selectedAction = "accept"; rejectionReason = "" }) { Text("پذیرش مرحله") }
                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-127", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-111", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { selectedAction = "reject"; rejectionReason = "" }) { Text("درخواست اصلاح") }
                    }
                } else if (allowedAction.isNotBlank()) {
                    Text("اقدام بعدی: " + if (allowedAction == "start") "شروع مرحله" else "ارسال برای بررسی")
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-128", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-112", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { selectedAction = allowedAction; rejectionReason = "" }) { Text("آماده‌سازی اقدام") }
                } else {
                    Text("این مرحله در وضعیت فعلی اقدام مستقیم ندارد.", style = MaterialTheme.typography.bodySmall)
                }
            }
            if (selectedAction.isNotBlank()) {
                Text("پیش‌نمایش اقدام: " + selectedAction + " برای " + selected?.optString("title").orEmpty())
                if (selectedAction == "reject") {
                    OutlinedTextField(value = rejectionReason, onValueChange = { rejectionReason = it }, modifier = Modifier.fillMaxWidth(), label = { Text("دلیل درخواست اصلاح (حداقل ۳ نویسه) *") })
                }
                Text("این اقدام فقط وضعیت مرحله را تغییر می‌دهد؛ هیچ محتوای یادگیری یا نتیجه‌ای به‌صورت خودکار تولید نمی‌شود.", style = MaterialTheme.typography.bodySmall)
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-129", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-113", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    busy = true
                    error = ""
                    scope.launch {
                        try {
                            val request = JSONObject().put("action", "growth_learning_step_action")
                                .put("module_key", "growth.learning").put("step_id", selectedId)
                                .put("step_action", selectedAction).put("confirm_final_write", true)
                            if (selectedAction == "reject") request.put("rejection_reason", rejectionReason.trim())
                            val result = api.function(request)
                            if (!result.optBoolean("saved")) throw IllegalStateException("تأیید ذخیره مرحله از سرور دریافت نشد.")
                            val reread = api.readPage("growth.learning", "growth_learning_mission_steps", 5, JSONObject().put("id", selectedId))
                            val rows = reread.optJSONArray("rows") ?: JSONArray()
                            val updated = (0 until rows.length()).mapNotNull { rows.optJSONObject(it) }.firstOrNull { it.optString("id") == selectedId }
                            val expected = when (selectedAction) { "start" -> "in_progress"; "submit" -> "submitted"; "accept" -> "accepted"; "reject" -> "rejected"; else -> "" }
                            if (updated?.optString("status") != expected) throw IllegalStateException("وضعیت جدید مرحله در بازخوانی تأیید نشد.")
                            selectedAction = ""
                            rejectionReason = ""
                            onSaved()
                        } catch (e: Exception) { error = e.message ?: "تغییر وضعیت مرحله ناموفق بود." }
                        finally { busy = false }
                    }
                }, enabled = !busy && (selectedAction != "reject" || rejectionReason.trim().length >= 3)) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی اقدام") }
            }
            if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
        }
    }
}

@Composable
private fun NativeAlfaAnalyticsPanel(tables: Map<String, JSONArray>, errors: Map<String, String>) {
    val pipeline = tables["alfa_pipeline_summary"] ?: JSONArray()
    val priorities = tables["alfa_priority_accounts"] ?: JSONArray()
    val contracts = tables["alfa_contracts"] ?: JSONArray()
    val followups = tables["alfa_followups"] ?: JSONArray()
    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "workspace-card-20", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("تحلیل زنده قیف و حساب‌ها", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            Text("این پنل فقط نماهای زنده و داده‌های منبع را نمایش می‌دهد؛ رتبه یا نرخ تبدیل جدیدی حدس زده نمی‌شود.", style = MaterialTheme.typography.bodySmall)
            Text("ردیف‌های خلاصه قیف: " + pipeline.length() + " • حساب‌های اولویت: " + priorities.length())
            if (errors["alfa_pipeline_summary"] != null) Text("خطای خواندن قیف: " + errors["alfa_pipeline_summary"], color = MaterialTheme.colorScheme.error)
            else (0 until pipeline.length()).forEach { index ->
                val row = pipeline.optJSONObject(index) ?: return@forEach
                Text(
                    row.optString("stage") + " • فرصت: " + row.optString("opportunity_count") +
                        " • ارزش: " + row.optString("pipeline_value") +
                        " • ارزش وزنی: " + row.optString("weighted_pipeline_value"),
                    style = MaterialTheme.typography.bodySmall
                )
            }
            Text("حساب‌های اولویت‌دار", fontWeight = FontWeight.SemiBold)
            if (errors["alfa_priority_accounts"] != null) Text("خطای خواندن حساب‌ها: " + errors["alfa_priority_accounts"], color = MaterialTheme.colorScheme.error)
            else (0 until minOf(priorities.length(), 12)).forEach { index ->
                val row = priorities.optJSONObject(index) ?: return@forEach
                Text(
                    row.optString("account_name") + " • امتیاز: " + row.optString("priority_score") +
                        " • وضعیت: " + row.optString("contact_status") +
                        " • مصرف تخمینی: " + row.optString("estimated_monthly_consumption_kg") + " kg",
                    style = MaterialTheme.typography.bodySmall
                )
            }
            Text("قراردادها: " + contracts.length() + " • پیگیری‌ها: " + followups.length(), style = MaterialTheme.typography.bodySmall)
            if (errors["alfa_contracts"] != null) Text("خطای خواندن قراردادها: " + errors["alfa_contracts"], color = MaterialTheme.colorScheme.error)
            if (errors["alfa_followups"] != null) Text("خطای خواندن پیگیری‌ها: " + errors["alfa_followups"], color = MaterialTheme.colorScheme.error)
        }
    }
}

@Composable
private fun NativeGrowthLearningSessionCreateForm(
    records: JSONArray, api: ApiClient, organizationId: String?, onSaved: () -> Unit
) {
    val draftFormKey = "native-workflow:growth-learning-session"
    val clearDraft = rememberNativeWorkflowDraftClearer(draftFormKey)
    val values = rememberNativeWorkflowDraftValues(draftFormKey)
    val scope = rememberCoroutineScope()
    val hasDraft = nativeWorkflowDraftExists(draftFormKey)
    var stage by rememberNativeWorkflowDraftStage(draftFormKey, hasDraft)
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    val date = values["session_date"].orEmpty().trim()
    val skill = values["skill"].orEmpty().trim()
    val duration = values["duration_minutes"].orEmpty().trim().toIntOrNull()
    val dateValid = nativeJalaliDateOrNull(date) != null
    val durationValid = values["duration_minutes"].orEmpty().isBlank() || (duration != null && duration > 0)
    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "workspace-card-21", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("ثبت جلسه یادگیری", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            if (stage == 0) {
                NativeWorkflowDraftResumeButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-130", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), draftFormKey, hasDraft) { stage = it }
                Text("جلسه‌های یادگیری ثبت‌شده: " + records.length())
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-131", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-114", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values.clear(); clearDraft(); values["session_date"] = nativeTodayJalali(); error = ""; stage = 1 }) { Text("＋ ثبت جلسه مطالعه") }
            } else if (stage == 1) {
                OutlinedTextField(value = date, onValueChange = { values["session_date"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("تاریخ جلسه شمسی YYYY/MM/DD *") })
                OutlinedTextField(value = skill, onValueChange = { values["skill"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("مهارت مورد مطالعه *") })
                OutlinedTextField(value = values["topic"].orEmpty(), onValueChange = { values["topic"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("موضوع جلسه") })
                OutlinedTextField(value = values["duration_minutes"].orEmpty(), onValueChange = { values["duration_minutes"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("مدت مطالعه (دقیقه)") })
                OutlinedTextField(value = values["learning_method"].orEmpty(), onValueChange = { values["learning_method"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("روش یادگیری / منبع") })
                OutlinedTextField(value = values["outcome"].orEmpty(), onValueChange = { values["outcome"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("خروجی واقعی جلسه") })
                OutlinedTextField(value = values["next_step"].orEmpty(), onValueChange = { values["next_step"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("گام بعدی") })
                OutlinedTextField(value = values["notes"].orEmpty(), onValueChange = { values["notes"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("یادداشت") })
                if (!dateValid) Text("تاریخ شمسی معتبر الزامی است.", color = MaterialTheme.colorScheme.error)
                if (skill.length < 2) Text("نام مهارت را وارد کنید.", color = MaterialTheme.colorScheme.error)
                if (!durationValid) Text("مدت مطالعه باید عدد صحیح مثبت باشد.", color = MaterialTheme.colorScheme.error)
                if (organizationId.isNullOrBlank()) Text("شناسه سازمان در نشست موجود نیست.", color = MaterialTheme.colorScheme.error)
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-132", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-115", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 0 }) { Text("انصراف") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-133", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-116", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 2 }, enabled = dateValid && skill.length >= 2 && durationValid && !organizationId.isNullOrBlank()) { Text("پیش‌نمایش") }
                }
            } else {
                Text("پیش‌نمایش نهایی؛ جلسه هنوز ثبت نشده است.", fontWeight = FontWeight.SemiBold)
                Text("مهارت: " + skill + " • تاریخ: " + date + " • مدت: " + (duration?.toString() ?: "ثبت نشده"))
                Text(values["topic"].orEmpty())
                Text(values["outcome"].orEmpty())
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-134", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-117", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 1 }, enabled = !busy) { Text("اصلاح") }
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-135", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-118", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    busy = true
                    error = ""
                    scope.launch {
                        try {
                            val session = api.validSession()
                            val payload = JSONObject().put("organization_id", organizationId).put("user_id", session.userId)
                                .put("session_date", nativeJalaliDateOrNull(date)?.toString() ?: throw IllegalArgumentException("تاریخ شمسی جلسه معتبر نیست."))
                                .put("skill", skill)
                            duration?.let { payload.put("duration_minutes", it) }
                            listOf("topic", "learning_method", "outcome", "next_step", "notes").forEach { key ->
                                values[key]?.trim()?.takeIf { it.isNotBlank() }?.let { payload.put(key, it) }
                            }
                            val result = api.write("growth.learning", "growth_learning_sessions", "insert", payload)
                            val saved = result.optJSONObject("data") ?: result.optJSONArray("data")?.optJSONObject(0) ?: throw IllegalStateException("پاسخ ثبت جلسه فاقد رکورد است.")
                            val id = saved.optString("id")
                            if (id.isBlank()) throw IllegalStateException("شناسه جلسه یادگیری دریافت نشد.")
                            val reread = api.readPage("growth.learning", "growth_learning_sessions", 5, JSONObject().put("id", id))
                            val rows = reread.optJSONArray("rows") ?: JSONArray()
                            if ((0 until rows.length()).mapNotNull { rows.optJSONObject(it) }.none { it.optString("id") == id && it.optString("user_id") == session.userId }) throw IllegalStateException("بازخوانی جلسه یادگیری و مالکیت آن تأیید نشد.")
                            values.clear(); clearDraft(); stage = 0; onSaved()
                        } catch (e: Exception) { error = e.message ?: "ثبت جلسه یادگیری ناموفق بود." }
                        finally { busy = false }
                    }
                }, enabled = !busy && dateValid && skill.length >= 2 && durationValid && !organizationId.isNullOrBlank()) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی و ثبت جلسه") }
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        }
    }
}

@Composable
private fun NativeGrowthGoalCreateForm(
    records: JSONArray, area: String, api: ApiClient, organizationId: String?, onSaved: () -> Unit
) {
    val draftFormKey = "native-workflow:growth-goal"
    val clearDraft = rememberNativeWorkflowDraftClearer(draftFormKey)
    val values = rememberNativeWorkflowDraftValues(draftFormKey)
    val scope = rememberCoroutineScope()
    val hasDraft = nativeWorkflowDraftExists(draftFormKey)
    var stage by rememberNativeWorkflowDraftStage(draftFormKey, hasDraft)
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    val title = values["title"].orEmpty().trim()
    val target = values["target_value"].orEmpty().trim()
    val current = values["current_value"].orEmpty().trim()
    val start = values["starts_on"].orEmpty().trim()
    val targetDate = values["target_date"].orEmpty().trim()
    val targetNumber = target.toDoubleOrNull()
    val currentNumber = current.toDoubleOrNull()
    val startDate = nativeJalaliDateOrNull(start)
    val targetDateValue = if (targetDate.isBlank()) null else nativeJalaliDateOrNull(targetDate)
    val valid = title.length >= 2 && startDate != null &&
        (target.isBlank() || (targetNumber != null && targetNumber >= 0)) &&
        currentNumber != null && currentNumber >= 0 &&
        (targetDate.isBlank() || (targetDateValue != null && !targetDateValue.isBefore(startDate)))
    val duplicate = (0 until records.length()).mapNotNull { records.optJSONObject(it) }.any {
        it.optString("area") == area && it.optString("title").equals(title, true) &&
            it.optString("status", "active") == "active" && title.isNotBlank()
    }
    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "workspace-card-22", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text(if (area == "finance") "هدف مالی / پس‌انداز" else "هدف تناسب‌اندام", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            if (stage == 0) {
                NativeWorkflowDraftResumeButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-136", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), draftFormKey, hasDraft) { stage = it }
                Text("هدف‌های ثبت‌شده در این حوزه: " + (0 until records.length()).count { records.optJSONObject(it)?.optString("area") == area })
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-137", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-119", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values.clear(); clearDraft(); values["starts_on"] = nativeTodayJalali(); error = ""; stage = 1 }) { Text("＋ تعریف هدف") }
            } else if (stage == 1) {
                OutlinedTextField(value = title, onValueChange = { values["title"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("عنوان هدف *") })
                OutlinedTextField(value = target, onValueChange = { values["target_value"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("مقدار هدف (اختیاری)") })
                OutlinedTextField(value = current, onValueChange = { values["current_value"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("مقدار فعلی *") })
                OutlinedTextField(value = values["unit"].orEmpty(), onValueChange = { values["unit"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("واحد اندازه‌گیری") })
                OutlinedTextField(value = start, onValueChange = { values["starts_on"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("تاریخ شروع شمسی YYYY/MM/DD *") })
                OutlinedTextField(value = targetDate, onValueChange = { values["target_date"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("تاریخ هدف شمسی YYYY/MM/DD (اختیاری)") })
                OutlinedTextField(value = values["notes"].orEmpty(), onValueChange = { values["notes"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("یادداشت") })
                if (duplicate) Text("هدف فعالی با همین عنوان در این حوزه وجود دارد.", color = MaterialTheme.colorScheme.error)
                if (!valid) Text("عنوان، مقادیر یا بازه تاریخ هدف معتبر نیست.", color = MaterialTheme.colorScheme.error)
                if (organizationId.isNullOrBlank()) Text("شناسه سازمان در نشست موجود نیست.", color = MaterialTheme.colorScheme.error)
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-138", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-120", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 0 }) { Text("انصراف") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-139", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-121", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 2 }, enabled = valid && !duplicate && !organizationId.isNullOrBlank()) { Text("پیش‌نمایش") }
                }
            } else {
                Text("پیش‌نمایش نهایی؛ هدف هنوز ثبت نشده است.", fontWeight = FontWeight.SemiBold)
                Text(title + " • " + area)
                Text("فعلی: " + current + " • هدف: " + target + " • واحد: " + values["unit"].orEmpty())
                Text("شروع: " + start + " • موعد: " + targetDate)
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-140", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-122", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 1 }, enabled = !busy) { Text("اصلاح") }
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-141", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-123", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    busy = true
                    error = ""
                    scope.launch {
                        try {
                            val session = api.validSession()
                            val payload = JSONObject().put("organization_id", organizationId).put("user_id", session.userId)
                                .put("title", title).put("area", area).put("current_value", currentNumber)
                                .put("starts_on", startDate.toString()).put("status", "active")
                            targetNumber?.let { payload.put("target_value", it) }
                            values["unit"]?.trim()?.takeIf { it.isNotBlank() }?.let { payload.put("unit", it) }
                            targetDateValue?.let { payload.put("target_date", it.toString()) }
                            values["notes"]?.trim()?.takeIf { it.isNotBlank() }?.let { payload.put("notes", it) }
                            val result = api.write(if (area == "finance") "growth.finance" else "growth.fitness", "growth_goals", "insert", payload)
                            val saved = result.optJSONObject("data") ?: result.optJSONArray("data")?.optJSONObject(0) ?: throw IllegalStateException("پاسخ ثبت هدف فاقد رکورد است.")
                            val id = saved.optString("id")
                            if (id.isBlank()) throw IllegalStateException("شناسه هدف دریافت نشد.")
                            val module = if (area == "finance") "growth.finance" else "growth.fitness"
                            val reread = api.readPage(module, "growth_goals", 5, JSONObject().put("id", id))
                            val rows = reread.optJSONArray("rows") ?: JSONArray()
                            if ((0 until rows.length()).mapNotNull { rows.optJSONObject(it) }.none { it.optString("id") == id && it.optString("user_id") == session.userId }) throw IllegalStateException("بازخوانی هدف و مالکیت آن تأیید نشد.")
                            values.clear(); clearDraft(); stage = 0; onSaved()
                        } catch (e: Exception) { error = e.message ?: "ثبت هدف ناموفق بود." }
                        finally { busy = false }
                    }
                }, enabled = !busy && valid && !duplicate && !organizationId.isNullOrBlank()) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی و ثبت هدف") }
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        }
    }
}

@Composable
private fun NativeGrowthRoutineDayCreateForm(
    days: JSONArray, api: ApiClient, organizationId: String?, onSaved: () -> Unit
) {
    val draftFormKey = "native-workflow:growth-routine-day"
    val clearDraft = rememberNativeWorkflowDraftClearer(draftFormKey)
    val values = rememberNativeWorkflowDraftValues(draftFormKey)
    val scope = rememberCoroutineScope()
    val hasDraft = nativeWorkflowDraftExists(draftFormKey)
    var stage by rememberNativeWorkflowDraftStage(draftFormKey, hasDraft)
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    val date = values["growth_date"].orEmpty().trim()
    val parsedDate = nativeJalaliDateOrNull(date)
    val challengeDay = values["challenge_day"].orEmpty().trim().ifBlank { "" }.toIntOrNull()
    val duplicate = (0 until days.length()).mapNotNull { days.optJSONObject(it) }
        .any { parsedDate != null && it.optString("growth_date") == parsedDate.toString() }
    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "workspace-card-23", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("برنامه‌ریزی روز", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            if (stage == 0) {
                NativeWorkflowDraftResumeButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-142", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), draftFormKey, hasDraft) { stage = it }
                Text("روزهای برنامه‌ریزی‌شده: " + days.length())
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-143", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-124", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { values.clear(); clearDraft(); values["growth_date"] = nativeTodayJalali(); error = ""; stage = 1 }) { Text("＋ ساخت روز برنامه") }
            } else if (stage == 1) {
                OutlinedTextField(value = date, onValueChange = { values["growth_date"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("تاریخ شمسی YYYY/MM/DD *") })
                OutlinedTextField(value = values["title"].orEmpty(), onValueChange = { values["title"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("عنوان روز") })
                OutlinedTextField(value = values["reflection"].orEmpty(), onValueChange = { values["reflection"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("تمرکز یا توضیح روز") })
                OutlinedTextField(value = values["challenge_day"].orEmpty(), onValueChange = { values["challenge_day"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("شماره روز چالش (اختیاری)") })
                if (parsedDate == null) Text("تاریخ شمسی معتبر الزامی است.", color = MaterialTheme.colorScheme.error)
                if (duplicate) Text("برای این تاریخ، روز برنامه از قبل وجود دارد.", color = MaterialTheme.colorScheme.error)
                if (values["challenge_day"].orEmpty().isNotBlank() && (challengeDay == null || challengeDay < 1)) Text("شماره روز چالش باید عدد صحیح مثبت باشد.", color = MaterialTheme.colorScheme.error)
                if (organizationId.isNullOrBlank()) Text("شناسه سازمان در نشست موجود نیست.", color = MaterialTheme.colorScheme.error)
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-144", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-125", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 0 }) { Text("انصراف") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-145", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-126", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 2 }, enabled = parsedDate != null && !duplicate && (values["challenge_day"].orEmpty().isBlank() || (challengeDay != null && challengeDay > 0)) && !organizationId.isNullOrBlank()) { Text("پیش‌نمایش") }
                }
            } else {
                Text("پیش‌نمایش نهایی؛ روز برنامه هنوز ثبت نشده است.", fontWeight = FontWeight.SemiBold)
                Text(date + " • " + values["title"].orEmpty())
                Text(values["reflection"].orEmpty())
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-146", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-127", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 1 }, enabled = !busy) { Text("اصلاح") }
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-147", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-128", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    busy = true
                    error = ""
                    scope.launch {
                        try {
                            val session = api.validSession()
                            val payload = JSONObject().put("organization_id", organizationId).put("user_id", session.userId)
                                .put("growth_date", parsedDate?.toString())
                                .put("jalali_date", parsedDate?.let { JalaliCalendar.fromGregorian(it) })
                                .put("daily_progress_percent", 0).put("status", "planned")
                            challengeDay?.let { payload.put("challenge_day", it) }
                            values["title"]?.trim()?.takeIf { it.isNotBlank() }?.let { payload.put("title", it) }
                            values["reflection"]?.trim()?.takeIf { it.isNotBlank() }?.let { payload.put("reflection", it) }
                            val result = api.write("growth.routine", "growth_days", "insert", payload)
                            val saved = result.optJSONObject("data") ?: result.optJSONArray("data")?.optJSONObject(0) ?: throw IllegalStateException("پاسخ ساخت روز برنامه فاقد رکورد است.")
                            val id = saved.optString("id")
                            if (id.isBlank()) throw IllegalStateException("شناسه روز برنامه دریافت نشد.")
                            val reread = api.readPage("growth.routine", "growth_days", 5, JSONObject().put("id", id))
                            val rows = reread.optJSONArray("rows") ?: JSONArray()
                            if ((0 until rows.length()).mapNotNull { rows.optJSONObject(it) }.none { it.optString("id") == id && it.optString("user_id") == session.userId && it.optString("growth_date") == parsedDate.toString() }) throw IllegalStateException("بازخوانی روز برنامه و مالکیت آن تأیید نشد.")
                            values.clear(); clearDraft(); stage = 0; onSaved()
                        } catch (e: Exception) { error = e.message ?: "ساخت روز برنامه ناموفق بود." }
                        finally { busy = false }
                    }
                }, enabled = !busy && parsedDate != null && !duplicate && !organizationId.isNullOrBlank()) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی و ساخت روز") }
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        }
    }
}

@Composable
private fun NativeGrowthRoutineActionCompletion(
    actions: JSONArray, api: ApiClient, onSaved: () -> Unit
) {
    val scope = rememberCoroutineScope()
    val draftFormKey = "native-workflow:growth-routine-action-completion"
    val draftValues = rememberNativeWorkflowDraftValues(draftFormKey)
    var selectedId by remember(draftFormKey) { mutableStateOf(draftValues["selected_id"].orEmpty()) }
    var preview by remember(draftFormKey) { mutableStateOf(draftValues["preview"] == "true") }
    LaunchedEffect(selectedId, preview) {
        draftValues["selected_id"] = selectedId
        draftValues["preview"] = preview.toString()
    }
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    val pending = (0 until actions.length()).mapNotNull { actions.optJSONObject(it) }
        .filter { !it.optBoolean("is_completed", false) }
    val selected = pending.firstOrNull { it.optString("id") == selectedId }
    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "workspace-card-24", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("تکمیل اقدام‌های برنامه", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            Text("اقدام‌های باز: " + pending.size)
            pending.take(30).forEach { action ->
                val id = action.optString("id")
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-148", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-129", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { selectedId = id; preview = false; error = "" }) {
                    Text((if (selectedId == id) "✓ " else "") + action.optString("title"))
                }
            }
            if (selected != null && !preview) {
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-149", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-130", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { preview = true }) { Text("آماده‌سازی تکمیل اقدام") }
            }
            if (selected != null && preview) {
                Text("پیش‌نمایش: وضعیت اقدام به انجام‌شده تغییر می‌کند.", fontWeight = FontWeight.SemiBold)
                Text(selected.optString("title"))
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-150", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-131", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { preview = false }, enabled = !busy) { Text("بازگشت") }
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-151", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-132", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    busy = true
                    error = ""
                    scope.launch {
                        try {
                            val session = api.validSession()
                            val payload = JSONObject().put("is_completed", true)
                                .put("completed_at", java.time.Instant.now().toString())
                            api.write("growth.routine", "growth_actions", "update", payload,
                                JSONObject().put("id", selectedId).put("user_id", session.userId))
                            val reread = api.readPage("growth.routine", "growth_actions", 5, JSONObject().put("id", selectedId))
                            val rows = reread.optJSONArray("rows") ?: JSONArray()
                            val updated = (0 until rows.length()).mapNotNull { rows.optJSONObject(it) }
                                .firstOrNull { it.optString("id") == selectedId }
                                ?: throw IllegalStateException("اقدام پس از ثبت در بازخوانی پیدا نشد.")
                            if (updated.optString("user_id") != session.userId ||
                                !updated.optBoolean("is_completed", false) ||
                                updated.optString("completed_at").isBlank()
                            ) throw IllegalStateException("بازخوانی تکمیل اقدام تأیید نشد.")
                            selectedId = ""; preview = false; onSaved()
                        } catch (e: Exception) { error = e.message ?: "تکمیل اقدام ناموفق بود." }
                        finally { busy = false }
                    }
                }, enabled = !busy) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی تکمیل اقدام") }
            }
            if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
        }
    }
}

@Composable
private fun NativeGrowthRoutineActionCreateForm(
    actions: JSONArray, days: JSONArray, api: ApiClient, organizationId: String?, onSaved: () -> Unit
) {
    val draftFormKey = "native-workflow:growth-routine-action"
    val clearDraft = rememberNativeWorkflowDraftClearer(draftFormKey)
    val values = rememberNativeWorkflowDraftValues(draftFormKey)
    val scope = rememberCoroutineScope()
    var selectedDayId by remember(draftFormKey) { mutableStateOf(values["growth_day_id"].orEmpty()) }
    val hasDraft = nativeWorkflowDraftExists(draftFormKey)
    var stage by rememberNativeWorkflowDraftStage(draftFormKey, hasDraft)
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    val dayRows = (0 until days.length()).mapNotNull { days.optJSONObject(it) }
    val selectedDay = dayRows.firstOrNull { it.optString("id") == selectedDayId }
    val title = values["title"].orEmpty().trim()
    val sort = values["sort_order"].orEmpty().ifBlank { "0" }.toIntOrNull()
    val scheduledAt = values["scheduled_at"].orEmpty().trim()
    val scheduledValid = scheduledAt.isBlank() || nativeJalaliDateTimeToInstantOrNull(scheduledAt) != null
    val duplicate = (0 until actions.length()).mapNotNull { actions.optJSONObject(it) }.any {
        it.optString("growth_day_id") == selectedDayId && it.optString("title").equals(title, true) && title.isNotBlank()
    }
    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "workspace-card-25", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("افزودن اقدام به برنامه روز", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            if (stage == 0) {
                NativeWorkflowDraftResumeButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-152", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), draftFormKey, hasDraft) { stage = it }
                Text("اقدام‌های ثبت‌شده: " + actions.length())
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-153", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-133", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { selectedDayId = ""; values.clear(); clearDraft(); values["sort_order"] = "0"; error = ""; stage = 1 }) { Text("＋ افزودن اقدام") }
            } else if (stage == 1) {
                dayRows.take(30).forEach { day ->
                    val id = day.optString("id")
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-154", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-134", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { selectedDayId = id; values["growth_day_id"] = id }) {
                        Text((if (selectedDayId == id) "✓ " else "") +
                            nativeDisplayWorkflowValue("growth_date", day.optString("growth_date")) +
                            " • " + day.optString("title"))
                    }
                }
                OutlinedTextField(value = title, onValueChange = { values["title"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("عنوان اقدام *") })
                OutlinedTextField(value = values["details"].orEmpty(), onValueChange = { values["details"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("جزئیات") })
                OutlinedTextField(value = values["sort_order"].orEmpty(), onValueChange = { values["sort_order"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("ترتیب نمایش (عدد صحیح صفر یا بیشتر)") })
                OutlinedTextField(value = scheduledAt, onValueChange = { values["scheduled_at"] = it }, modifier = Modifier.fillMaxWidth(), label = { Text("زمان‌بندی شمسی YYYY/MM/DD HH:mm تهران (اختیاری)") })
                if (selectedDay == null) Text("یک روز برنامه معتبر انتخاب کنید.", color = MaterialTheme.colorScheme.error)
                if (title.length < 2) Text("عنوان اقدام الزامی است.", color = MaterialTheme.colorScheme.error)
                if (sort == null || sort < 0) Text("ترتیب نمایش باید عدد صحیح غیرمنفی باشد.", color = MaterialTheme.colorScheme.error)
                if (!scheduledValid) Text("زمان‌بندی شمسی معتبر نیست.", color = MaterialTheme.colorScheme.error)
                if (duplicate) Text("اقدامی با همین عنوان برای این روز از قبل وجود دارد.", color = MaterialTheme.colorScheme.error)
                if (organizationId.isNullOrBlank()) Text("شناسه سازمان در نشست موجود نیست.", color = MaterialTheme.colorScheme.error)
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-155", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-135", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 0 }) { Text("انصراف") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-156", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-136", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 2 }, enabled = selectedDay != null && title.length >= 2 && sort != null && sort >= 0 && scheduledValid && !duplicate && !organizationId.isNullOrBlank()) { Text("پیش‌نمایش") }
                }
            } else {
                Text("پیش‌نمایش نهایی؛ اقدام هنوز ثبت نشده است.", fontWeight = FontWeight.SemiBold)
                Text(title + " • روز: " + selectedDay?.optString("jalali_date").orEmpty())
                Text(values["details"].orEmpty())
                Text("زمان‌بندی: " + scheduledAt)
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-157", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-137", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { stage = 1 }, enabled = !busy) { Text("اصلاح") }
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-158", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-138", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    busy = true
                    error = ""
                    scope.launch {
                        try {
                            val session = api.validSession()
                            val payload = JSONObject().put("organization_id", organizationId).put("user_id", session.userId)
                                .put("growth_day_id", selectedDayId).put("title", title).put("sort_order", sort)
                                .put("is_completed", false)
                            values["details"]?.trim()?.takeIf { it.isNotBlank() }?.let { payload.put("details", it) }
                            if (scheduledAt.isNotBlank()) payload.put("scheduled_at", nativeJalaliDateTimeToInstantOrNull(scheduledAt)?.toString() ?: throw IllegalArgumentException("زمان‌بندی شمسی معتبر نیست."))
                            val result = api.write("growth.routine", "growth_actions", "insert", payload)
                            val saved = result.optJSONObject("data") ?: result.optJSONArray("data")?.optJSONObject(0) ?: throw IllegalStateException("پاسخ ثبت اقدام فاقد رکورد است.")
                            val id = saved.optString("id")
                            if (id.isBlank()) throw IllegalStateException("شناسه اقدام دریافت نشد.")
                            val reread = api.readPage("growth.routine", "growth_actions", 5, JSONObject().put("id", id))
                            val rows = reread.optJSONArray("rows") ?: JSONArray()
                            if ((0 until rows.length()).mapNotNull { rows.optJSONObject(it) }.none { it.optString("id") == id && it.optString("user_id") == session.userId && it.optString("growth_day_id") == selectedDayId }) throw IllegalStateException("بازخوانی اقدام و ارتباط آن با روز برنامه تأیید نشد.")
                            values.clear(); clearDraft(); selectedDayId = ""; stage = 0; onSaved()
                        } catch (e: Exception) { error = e.message ?: "ثبت اقدام ناموفق بود." }
                        finally { busy = false }
                    }
                }, enabled = !busy && selectedDay != null && title.length >= 2 && sort != null && sort >= 0 && scheduledValid && !duplicate && !organizationId.isNullOrBlank()) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی و ثبت اقدام") }
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        }
    }
}

@Composable
private fun NativeGrowthRoutineTaskActions(
    records: JSONArray, api: ApiClient, onSaved: () -> Unit
) {
    val scope = rememberCoroutineScope()
    val draftFormKey = "native-workflow:growth-routine-task-completion"
    val draftValues = rememberNativeWorkflowDraftValues(draftFormKey)
    var selectedId by remember(draftFormKey) { mutableStateOf(draftValues["selected_id"].orEmpty()) }
    var preview by remember(draftFormKey) { mutableStateOf(draftValues["preview"] == "true") }
    LaunchedEffect(selectedId, preview) {
        draftValues["selected_id"] = selectedId
        draftValues["preview"] = preview.toString()
    }
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    val tasks = (0 until records.length()).mapNotNull { records.optJSONObject(it) }
        .filter { !it.optBoolean("is_completed", false) }
    val selected = tasks.firstOrNull { it.optString("id") == selectedId }
    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "workspace-card-26", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("اجرای چک‌لیست روزانه", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            Text("وظایف باز: " + tasks.size)
            tasks.take(30).forEach { task ->
                val id = task.optString("id")
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-159", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-139", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { selectedId = id; preview = false; error = "" }) {
                    Text((if (selectedId == id) "✓ " else "") + task.optString("title") +
                        " • " + nativeDisplayWorkflowValue("task_date", task.optString("task_date")))
                }
            }
            if (selected != null && !preview) {
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-160", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-140", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { preview = true }) { Text("آماده‌سازی ثبت انجام وظیفه") }
            }
            if (selected != null && preview) {
                Text("پیش‌نمایش: این وظیفه به‌عنوان انجام‌شده ثبت می‌شود.", fontWeight = FontWeight.SemiBold)
                Text(selected.optString("title") + " • " +
                    nativeDisplayWorkflowValue("task_date", selected.optString("task_date")))
                Text("این تغییر فقط وضعیت همین وظیفه را به‌روزرسانی می‌کند؛ حذف یا تغییر سایر سوابق انجام نمی‌شود.", style = MaterialTheme.typography.bodySmall)
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-161", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-141", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { preview = false }, enabled = !busy) { Text("بازگشت") }
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-162", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-142", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    busy = true
                    error = ""
                    scope.launch {
                        try {
                            val session = api.validSession()
                            val payload = JSONObject()
                                .put("is_completed", true)
                                .put("completed_at", java.time.Instant.now().toString())
                            api.write(
                                "growth.routine",
                                "daily_tasks",
                                "update",
                                payload,
                                JSONObject().put("id", selectedId).put("user_id", session.userId)
                            )
                            val reread = api.readPage("growth.routine", "daily_tasks", 5, JSONObject().put("id", selectedId))
                            val rows = reread.optJSONArray("rows") ?: JSONArray()
                            val updated = (0 until rows.length()).mapNotNull { rows.optJSONObject(it) }
                                .firstOrNull { it.optString("id") == selectedId }
                                ?: throw IllegalStateException("وظیفه پس از ثبت در بازخوانی پیدا نشد.")
                            if (updated.optString("user_id") != session.userId ||
                                !updated.optBoolean("is_completed", false) ||
                                updated.optString("completed_at").isBlank()
                            ) throw IllegalStateException("بازخوانی وضعیت انجام وظیفه تأیید نشد.")
                            selectedId = ""
                            preview = false
                            onSaved()
                        } catch (e: Exception) {
                            error = e.message ?: "ثبت انجام وظیفه ناموفق بود."
                        } finally {
                            busy = false
                        }
                    }
                }, enabled = !busy) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی و ثبت انجام") }
            }
            if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
        }
    }
}

private fun nativeDisplayWorkflowValue(key: String, value: String): String {
    val dateKeys = setOf(
        "expected_decision_date", "needed_by", "validity_until", "quote_valid_until",
        "evidence_date", "entry_date", "workout_date", "starts_on", "ends_on",
        "log_date", "task_date", "deadline_on", "session_date", "growth_date"
    )
    if (key in dateKeys) {
        val date = nativeJalaliDateOrNull(value.take(10))
        if (date != null) return JalaliCalendar.fromGregorian(date)
    }
    val timestampKeys = setOf(
        "next_action_at", "interaction_at", "sent_at", "created_at", "updated_at",
        "submitted_at", "reviewed_at", "completed_at", "scheduled_at"
    )
    if (key in timestampKeys) {
        val instant = runCatching { java.time.Instant.parse(value) }
            .recoverCatching { java.time.OffsetDateTime.parse(value).toInstant() }
            .getOrNull()
        if (instant != null) {
            val local = instant.atZone(java.time.ZoneId.of("Asia/Tehran"))
            return JalaliCalendar.fromGregorian(local.toLocalDate()) +
                " " + "%02d:%02d".format(local.hour, local.minute)
        }
    }
    return value
}

@Composable
private fun NativeDomainRecordCard(moduleKey: String, record: JSONObject, table: String, api: ApiClient, onSaved: () -> Unit) {
    var expanded by remember(record.optString("id")) { mutableStateOf(false) }
    var editing by remember(record.optString("id")) { mutableStateOf(false) }
    var saving by remember(record.optString("id")) { mutableStateOf(false) }
    var editError by remember(record.optString("id")) { mutableStateOf("") }
    val scope = rememberCoroutineScope()
    val editableValues = remember(record.optString("id")) { mutableStateMapOf<String, String>() }
    val title = when (moduleKey) {
        "alfa.accounts" -> record.optString("account_name")
        "alfa.opportunities" -> record.optString("title")
        "alfa.requirements" -> record.optString("product_category")
        "alfa.evidence" -> record.optString("title")
        "alfa.suppliers" -> record.optString("supplier_name", record.optString("name"))
        "alfa.quotes" -> record.optString("product_or_service")
        "alfa.proposals" -> record.optString("proposal_code", record.optString("proposal_type"))
        "alfa.followups" -> record.optString("next_action", record.optString("contact_name"))
        "growth.finance" -> record.optString("description", record.optString("category"))
        "growth.fitness" -> record.optString("workout_type")
        "growth.habits" -> record.optString("name")
        "growth.health" -> nativeDisplayWorkflowValue("log_date", record.optString("log_date"))
        "growth.learning" -> record.optString("title")
        "growth.routine" -> record.optString("title")
        else -> record.optString("title")
    }.ifBlank { "پرونده بدون عنوان" }
    val fields = when (moduleKey) {
        "alfa.accounts" -> listOf("account_type", "industry", "province", "city", "contact_status", "primary_contact_name", "primary_contact_role", "primary_contact_phone", "primary_contact_email", "estimated_monthly_consumption_kg", "priority_score", "next_action_at", "notes")
        "alfa.opportunities" -> listOf("stage", "opportunity_type", "probability_percent", "estimated_invoice_value", "currency", "expected_decision_date", "evidence_quality")
        "alfa.requirements" -> listOf("product_category", "product_specification", "estimated_monthly_quantity", "unit", "estimated_unit_price", "target_unit_price", "delivery_frequency", "packaging_requirements", "quality_or_brand_requirements", "certainty", "notes")
        "alfa.evidence" -> listOf("evidence_type", "verification_status", "evidence_date", "observed_supplier", "observed_products", "observed_quantity", "observed_value", "currency", "evidence_summary", "source_url")
        "alfa.suppliers" -> listOf("supplier_type", "product_categories", "province", "city", "verification_status", "contact_name", "contact_phone", "website", "capacity_notes", "payment_terms", "delivery_terms", "notes")
        "alfa.quotes" -> listOf("product_or_service", "specification", "unit", "unit_price", "currency", "minimum_order_quantity", "lead_time_days", "quote_valid_until", "shipping_cost", "payment_terms", "quote_status", "notes")
        "alfa.proposals" -> listOf("proposal_code", "proposal_type", "total_value", "currency", "gross_margin_percent", "validity_until", "delivery_terms", "payment_terms", "document_ref", "status", "sent_at", "notes")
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
        else key to nativeDisplayWorkflowValue(key, value.toString())
    }
    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "workspace-card-27", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)).clickable { expanded = !expanded }) {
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
                if (table.isNotBlank() && record.optString("id").isNotBlank()) {
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-163", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-143", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                        editing = !editing
                        editError = ""
                        if (editing) fields.forEach { key ->
                            val value = record.opt(key)
                            editableValues[key] = if (value == null || value == JSONObject.NULL) "" else value.toString()
                        }
                    }, enabled = !saving) { Text(if (editing) "بستن ویرایش" else "ویرایش پرونده") }
                }
                if (editing) {
                    Text("فقط فیلدهای مجاز همین پرونده تغییر می‌کنند؛ شناسه و سازمان دست‌نخورده می‌مانند.", style = MaterialTheme.typography.bodySmall)
                    fields.forEach { key ->
                        val original = record.opt(key)
                        if (original == null || original == JSONObject.NULL || original is String || original is Number) {
                            OutlinedTextField(
                                value = editableValues[key].orEmpty(),
                                onValueChange = { editableValues[key] = it },
                                modifier = Modifier.fillMaxWidth(),
                                label = { Text(nativeWorkflowEditLabel(key)) },
                                minLines = if (key in setOf("notes", "address", "evidence_summary", "expected_result", "source_notes", "capacity_notes", "payment_terms", "delivery_terms", "objection", "commitment")) 2 else 1
                            )
                        }
                    }
                    if (editError.isNotBlank()) Text(editError, color = MaterialTheme.colorScheme.error, style = MaterialTheme.typography.bodySmall)
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-164", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-144", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { editing = false }, enabled = !saving) { Text("لغو تغییرات") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-workspace-165", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-workspace-145", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                        val payload = JSONObject()
                        var invalid = ""
                        fields.forEach { key ->
                            val original = record.opt(key)
                            val raw = editableValues[key].orEmpty().trim()
                            if (original == null || original == JSONObject.NULL || original is String) {
                                payload.put(key, raw)
                                if (raw.isBlank() && original is String && key in nativeWorkflowRequiredFields(moduleKey)) invalid = nativeWorkflowEditLabel(key)
                            } else if (original is Number) {
                                if (raw.isBlank()) {
                                    if (key in nativeWorkflowRequiredFields(moduleKey)) invalid = nativeWorkflowEditLabel(key) else payload.put(key, JSONObject.NULL)
                                } else {
                                    val parsed: Number? = if (original is Int || original is Long) raw.toLongOrNull() else raw.toDoubleOrNull()
                                    if (parsed == null || (parsed is Double && !parsed.isFinite())) invalid = nativeWorkflowEditLabel(key) else payload.put(key, parsed)
                                }
                            }
                        }
                        if (invalid.isNotBlank()) {
                            editError = "مقدار «$invalid» معتبر نیست یا خالی مانده است."
                        } else if (payload.length() == 0) {
                            editError = "تغییری برای ذخیره وجود ندارد."
                        } else {
                            saving = true
                            editError = ""
                            scope.launch {
                                try {
                                    val session = api.validSession()
                                    val filters = JSONObject().put("id", record.optString("id"))
                                    record.optString("organization_id").takeIf { it.isNotBlank() }?.let { filters.put("organization_id", it) }
                                    record.optString("user_id").takeIf { it.isNotBlank() }?.let { filters.put("user_id", it) }
                                    api.write(moduleKey, table, "update", payload, filters)
                                    val reread = api.readPage(moduleKey, table, 5, JSONObject().put("id", record.optString("id")))
                                    val rows = reread.optJSONArray("rows") ?: JSONArray()
                                    val updated = (0 until rows.length()).mapNotNull { rows.optJSONObject(it) }
                                        .firstOrNull { it.optString("id") == record.optString("id") }
                                        ?: throw IllegalStateException("پرونده پس از ذخیره در بازخوانی پیدا نشد.")
                                    if (updated.optString("organization_id") != record.optString("organization_id") ||
                                        (record.has("user_id") && updated.optString("user_id") != session.userId)
                                    ) throw IllegalStateException("مالکیت پرونده پس از ذخیره تأیید نشد.")
                                    payload.keys().forEach { key ->
                                        val expected = payload.opt(key)
                                        val actual = updated.opt(key)
                                        if (expected == JSONObject.NULL) {
                                            if (actual != null && actual != JSONObject.NULL && actual.toString().isNotBlank()) throw IllegalStateException("تطبیق فیلد ${nativeWorkflowEditLabel(key)} ناموفق بود.")
                                        } else if (actual == null || actual.toString() != expected.toString()) {
                                            throw IllegalStateException("تطبیق فیلد ${nativeWorkflowEditLabel(key)} ناموفق بود.")
                                        }
                                    }
                                    editing = false
                                    expanded = false
                                    onSaved()
                                } catch (e: Exception) {
                                    editError = e.message ?: "ذخیرهٔ تغییرات ناموفق بود."
                                } finally { saving = false }
                            }
                        }
                    }, enabled = !saving) { Text(if (saving) "در حال ذخیره و راستی‌آزمایی…" else "تأیید نهایی و ذخیرهٔ تغییرات") }
                }
            }
        }
    }
}


private fun nativeWorkflowRequiredFields(moduleKey: String): Set<String> = when (moduleKey) {
    "alfa.accounts" -> setOf("account_name", "account_type", "contact_status", "priority_score")
    "alfa.opportunities" -> setOf("title", "opportunity_type", "stage", "currency", "probability_percent", "evidence_quality")
    "alfa.requirements" -> setOf("product_category", "unit", "certainty")
    "alfa.evidence" -> setOf("account_id", "evidence_type", "title", "currency", "verification_status")
    "alfa.suppliers" -> setOf("supplier_name", "supplier_type", "verification_status")
    "alfa.quotes" -> setOf("supplier_id", "product_or_service", "unit", "unit_price", "currency", "quote_status")
    "alfa.proposals" -> setOf("opportunity_id", "proposal_type", "currency", "status")
    "alfa.followups" -> setOf("account_id", "channel", "interaction_at")
    "growth.finance" -> setOf("entry_date", "entry_type", "category", "amount", "currency")
    "growth.fitness" -> setOf("workout_date", "workout_type")
    "growth.habits" -> setOf("name", "target_per_week", "is_active", "starts_on")
    "growth.health" -> setOf("log_date", "morning_mobility_done", "exercise_done")
    "growth.learning" -> setOf("title", "skill", "expected_result", "starts_on", "duration_days", "status")
    "growth.routine" -> setOf("task_date", "title", "sort_order", "is_completed")
    else -> emptySet()
}

private fun nativeWorkflowEditLabel(key: String): String = when (key) {
    "account_name" -> "نام سازمان"
    "title" -> "عنوان"
    "notes" -> "یادداشت"
    "address" -> "نشانی"
    "amount" -> "مبلغ"
    "category" -> "دسته"
    "status" -> "وضعیت"
    "stage" -> "مرحله"
    "next_action_at" -> "زمان اقدام بعدی (ISO)"
    "expected_decision_date" -> "تاریخ تصمیم (ISO)"
    "entry_date" -> "تاریخ ثبت (ISO)"
    "workout_date" -> "تاریخ تمرین (ISO)"
    "log_date" -> "تاریخ گزارش (ISO)"
    "task_date" -> "تاریخ وظیفه (ISO)"
    "starts_on" -> "تاریخ شروع (ISO)"
    "ends_on" -> "تاریخ پایان (ISO)"
    "deadline_on" -> "مهلت (ISO)"
    "quote_valid_until" -> "اعتبار قیمت (ISO)"
    "validity_until" -> "اعتبار پیشنهاد (ISO)"
    "interaction_at" -> "زمان تعامل (ISO)"
    "sent_at" -> "زمان ارسال (ISO)"
    else -> key.replace('_', ' ')
}
