package com.alfadragon.app

import android.Manifest
import android.view.SoundEffectConstants
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Paint
import android.graphics.Typeface
import android.graphics.pdf.PdfDocument
import android.text.Layout
import android.text.StaticLayout
import android.text.TextDirectionHeuristics
import android.text.TextPaint
import android.content.Intent
import android.app.NotificationManager
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.DocumentsContract
import android.provider.Settings
import androidx.activity.ComponentActivity
import androidx.activity.compose.BackHandler
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.compose.setContent
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.Checkbox
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Slider
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.MutableState
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.runtime.snapshotFlow
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.draw.clip
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextDirection
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.draw.shadow
import androidx.core.content.ContextCompat
import androidx.core.app.NotificationManagerCompat
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.compose.LocalLifecycleOwner
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import kotlinx.coroutines.delay
import org.json.JSONArray
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL
import java.time.Instant
import java.text.NumberFormat
import java.util.Locale
import java.time.LocalDate
import java.time.OffsetDateTime
import java.time.ZoneId
import java.util.UUID
import java.io.File
import java.io.FileOutputStream
import java.security.MessageDigest

class MainActivity : ComponentActivity() {
    private val notificationModule = mutableStateOf<String?>(null)
    private val notificationRecordType = mutableStateOf<String?>(null)
    private val notificationRecordId = mutableStateOf<String?>(null)
    private val authCallbackUrl = mutableStateOf<String?>(null)

    private fun consumeAuthIntent(intent: Intent?) {
        val uri = intent?.data ?: return
        if (uri.scheme == "alfadragon" && uri.host == "auth" && uri.path == "/callback") {
            authCallbackUrl.value = uri.toString()
        }
    }

    private fun consumeNotificationIntent(intent: Intent?) {
        if (intent == null) return
        notificationModule.value = intent.getStringExtra("open_module")
        notificationRecordType.value = intent.getStringExtra("record_type")
        notificationRecordId.value = intent.getStringExtra("record_id")
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        consumeNotificationIntent(intent)
        consumeAuthIntent(intent)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        consumeNotificationIntent(intent)
        consumeAuthIntent(intent)
        val store = SecureSessionStore(applicationContext)
        val api = ApiClient(store)
        setContent {
            CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl) {
                AlfaDragonTheme {
                    Surface(modifier = Modifier.fillMaxSize(), color = MaterialTheme.colorScheme.background) {
                        AlfaDragonApp(
                            api = api,
                            store = store,
                            notificationModule = notificationModule.value,
                            notificationRecordType = notificationRecordType.value,
                            notificationRecordId = notificationRecordId.value,
                            authCallbackUrl = authCallbackUrl.value,
                            onAuthCallbackHandled = { authCallbackUrl.value = null },
                            onNotificationHandled = {
                                notificationModule.value = null
                                notificationRecordType.value = null
                                notificationRecordId.value = null
                            },
                            openSettings = { target -> DeviceBackgroundSettings.open(this@MainActivity, target) }
                        )
                    }
                }
            }
        }
    }
}

internal data class ModuleItem(val key: String, val title: String, val parent: String?, val sortOrder: Int = 0)
private data class VisitDraft(
    val organizationId: String,
    val cafeId: String?,
    val createProfile: Boolean,
    val cafe: JSONObject,
    val contact: JSONObject?,
    val territory: JSONObject,
    val visit: JSONObject
)

internal val LocalNativeTextOutlineColor = staticCompositionLocalOf { Color(0xFF111111) }
internal val LocalNativeFrameColor = staticCompositionLocalOf { Color(0xFFC5CDD5) }
internal val LocalNativeLayoutEditMode = staticCompositionLocalOf { false }
internal val LocalNativeLayoutRevision = staticCompositionLocalOf { 0 }
internal val LocalNativeLayoutScope = staticCompositionLocalOf { "global" }

private val AlfaDragonColors = lightColorScheme(
    primary = Color(0xFF65CFF2),
    onPrimary = Color(0xFF111111),
    secondary = Color(0xFFC5CDD5),
    onSecondary = Color(0xFF111111),
    tertiary = Color(0xFF55D6A4),
    onTertiary = Color(0xFF111111),
    background = Color(0xFFFFFFFF),
    onBackground = Color(0xFF111111),
    surface = Color(0xFFFFFFFF),
    onSurface = Color(0xFF111111),
    surfaceVariant = Color(0xFFF1F6F8),
    onSurfaceVariant = Color(0xFF293C43),
    error = Color(0xFFC43D3D),
    onError = Color.White
)

@Composable
private fun NativeDialogTitle(title: String, onClose: () -> Unit) {
    Row(
        modifier = Modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(title, modifier = Modifier.weight(1f), fontWeight = FontWeight.SemiBold)
        TextButton(onClick = onClose, modifier = Modifier.nativePressFeedback()) { Text("×") }
    }
}

@Composable
private fun NativeHeaderSquare(symbol: String, tint: Color, enabled: Boolean = true, onClick: () -> Unit) {
    val iconColor = if (enabled) tint else Color.DarkGray
    val view = LocalView.current
    var pressed by remember { mutableStateOf(false) }
    val scale by animateFloatAsState(if (pressed) 0.92f else 1f, animationSpec = tween(90), label = "headerPressScale")
    Box(
        modifier = Modifier
            .size(38.dp)
            .graphicsLayer(scaleX = scale, scaleY = scale)
            .clip(RoundedCornerShape(5.dp))
            .background(Brush.verticalGradient(listOf(Color(0xFF292929), Color(0xFF050505))))
            .border(1.dp, Color(0xFFB8C0C8), RoundedCornerShape(5.dp))
            .pointerInput(enabled, view) {
                if (enabled) awaitEachGesture {
                    awaitFirstDown(requireUnconsumed = false)
                    pressed = true
                    var completed = false
                    try {
                        do { val event = awaitPointerEvent() } while (event.changes.any { it.pressed })
                        completed = true
                    } finally { pressed = false }
                    if (completed) view.playSoundEffect(SoundEffectConstants.CLICK)
                }
            }
            .clickable(enabled = enabled, onClick = onClick),
        contentAlignment = Alignment.Center
    ) {
        when (symbol) {
            "bell" -> Canvas(Modifier.size(22.dp)) {
                val w = size.width
                val h = size.height
                val path = Path().apply {
                    moveTo(w * 0.22f, h * 0.72f)
                    cubicTo(w * 0.31f, h * 0.64f, w * 0.28f, h * 0.43f, w * 0.36f, h * 0.27f)
                    cubicTo(w * 0.43f, h * 0.13f, w * 0.57f, h * 0.13f, w * 0.64f, h * 0.27f)
                    cubicTo(w * 0.72f, h * 0.43f, w * 0.69f, h * 0.64f, w * 0.78f, h * 0.72f)
                }
                drawPath(path, iconColor, style = Stroke(width = 2.dp.toPx(), cap = StrokeCap.Round))
                drawLine(iconColor, Offset(w * 0.2f, h * 0.75f), Offset(w * 0.8f, h * 0.75f), strokeWidth = 2.dp.toPx(), cap = StrokeCap.Round)
                drawCircle(iconColor, radius = 1.5.dp.toPx(), center = Offset(w * 0.5f, h * 0.87f))
            }
            "reticle" -> Canvas(Modifier.size(22.dp)) {
                val center = Offset(size.width / 2f, size.height / 2f)
                val radius = 8.dp.toPx()
                val gap = 2.5.dp.toPx()
                val stroke = 1.7.dp.toPx()
                drawCircle(iconColor, radius = radius, center = center, style = Stroke(width = stroke))
                drawLine(iconColor, Offset(center.x - radius - 2.dp.toPx(), center.y), Offset(center.x - gap, center.y), strokeWidth = stroke)
                drawLine(iconColor, Offset(center.x + gap, center.y), Offset(center.x + radius + 2.dp.toPx(), center.y), strokeWidth = stroke)
                drawLine(iconColor, Offset(center.x, center.y - radius - 2.dp.toPx()), Offset(center.x, center.y - gap), strokeWidth = stroke)
                drawLine(iconColor, Offset(center.x, center.y + gap), Offset(center.x, center.y + radius + 2.dp.toPx()), strokeWidth = stroke)
                drawCircle(iconColor, radius = 1.4.dp.toPx(), center = center)
            }
            else -> Text(symbol, color = iconColor, fontWeight = FontWeight.Black)
        }
    }
}

private fun missionIsDue(deadline: String): Boolean {
    if (deadline.isBlank()) return false
    val instant = runCatching { Instant.parse(deadline) }
        .recoverCatching { OffsetDateTime.parse(deadline).toInstant() }
        .recoverCatching {
            val date = LocalDate.parse(deadline.take(10))
            date.plusDays(1).atStartOfDay(ZoneId.of("Asia/Tehran")).toInstant().minusSeconds(1)
        }.getOrNull() ?: return false
    return !instant.isAfter(Instant.now())
}

private fun parseNativeDecimal(value: String): java.math.BigDecimal? {
    val normalized = value.trim()
        .replace("٬", "").replace(",", "").replace(" ", "").replace("٫", ".")
        .replace('۰','0').replace('۱','1').replace('۲','2').replace('۳','3').replace('۴','4')
        .replace('۵','5').replace('۶','6').replace('۷','7').replace('۸','8').replace('۹','9')
        .replace('٠','0').replace('١','1').replace('٢','2').replace('٣','3').replace('٤','4')
        .replace('٥','5').replace('٦','6').replace('٧','7').replace('٨','8').replace('٩','9')
    return normalized.toBigDecimalOrNull()
}

private fun missionCustomerId(mission: JSONObject, followups: List<JSONObject>): String {
    val direct = mission.optString("cafe_id").ifBlank { mission.optString("customer_id") }
    if (direct.isNotBlank() && direct != "null") return direct
    val sourceId = mission.optString("source_record_id")
    val sourceType = mission.optString("source_record_type")
    if (sourceType == "customer_followups") {
        return followups.firstOrNull { it.optString("id") == sourceId }?.optString("cafe_id").orEmpty()
    }
    return ""
}

@Composable
private fun AlfaDragonTheme(content: @Composable () -> Unit) {
    MaterialTheme(colorScheme = AlfaDragonColors, content = content)
}

internal fun nativeProfileImageFile(context: Context, userId: String, kind: String, recordId: String, slot: String = "profile"): File {
    val digest = MessageDigest.getInstance("SHA-256")
        .digest("$userId:$kind:$recordId".toByteArray(Charsets.UTF_8))
        .joinToString("") { "%02x".format(it) }
    val suffix = if (slot == "profile") "" else "-$slot"
    return File(File(context.filesDir, "device-profile-images"), "$digest$suffix.jpg")
}

internal fun saveNativeProfileImage(context: Context, userId: String, kind: String, recordId: String, uri: Uri, slot: String = "profile") {
    require(userId.isNotBlank() && recordId.isNotBlank()) { "شناسه حساب یا پرونده معتبر نیست." }
    val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
    context.contentResolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, bounds) }
    if (bounds.outWidth <= 0 || bounds.outHeight <= 0) throw IllegalStateException("فایل انتخاب‌شده تصویر معتبر نیست.")
    var sampleSize = 1
    while (maxOf(bounds.outWidth, bounds.outHeight) / sampleSize > 1800) sampleSize *= 2
    val decodeOptions = BitmapFactory.Options().apply { inSampleSize = sampleSize }
    val decoded = context.contentResolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, decodeOptions) }
        ?: throw IllegalStateException("خواندن تصویر انتخاب‌شده ممکن نشد.")
    val scale = minOf(1f, 1200f / maxOf(decoded.width, decoded.height).toFloat())
    val bitmap = if (scale < 1f) Bitmap.createScaledBitmap(decoded, (decoded.width * scale).toInt().coerceAtLeast(1), (decoded.height * scale).toInt().coerceAtLeast(1), true) else decoded
    val file = nativeProfileImageFile(context, userId, kind, recordId, slot)
    file.parentFile?.mkdirs()
    FileOutputStream(file).use { output ->
        if (!bitmap.compress(Bitmap.CompressFormat.JPEG, 84, output)) throw IllegalStateException("فشرده‌سازی تصویر ناموفق بود.")
        output.flush()
        output.fd.sync()
    }
    if (bitmap !== decoded) bitmap.recycle()
    decoded.recycle()
}

internal fun loadNativeProfileImage(context: Context, userId: String, kind: String, recordId: String, slot: String = "profile"): Bitmap? {
    val file = nativeProfileImageFile(context, userId, kind, recordId, slot)
    if (!file.isFile || file.length() <= 0L) return null
    return BitmapFactory.decodeFile(file.absolutePath)
}

@Composable
internal fun NativeDeviceProfileImage(userId: String, kind: String, recordId: String, refreshKey: Int) {
    val context = LocalContext.current
    val bitmap = remember(userId, kind, recordId, refreshKey) {
        runCatching { loadNativeProfileImage(context, userId, kind, recordId) }.getOrNull()
    }
    if (bitmap != null) {
        Image(bitmap.asImageBitmap(), contentDescription = "تصویر پروفایل", modifier = Modifier.size(64.dp).clip(CircleShape), contentScale = ContentScale.Crop)
    } else {
        Box(Modifier.size(64.dp).clip(CircleShape), contentAlignment = Alignment.Center) {
            Text("＋", color = MaterialTheme.colorScheme.primary, fontWeight = FontWeight.Bold)
        }
    }
}

@Composable
internal fun NativeDeviceBackgroundImage(
    userId: String,
    kind: String,
    recordId: String,
    refreshKey: Int,
    alpha: Float = 0.28f,
    modifier: Modifier = Modifier
) {
    val context = LocalContext.current
    val bitmap = remember(userId, kind, recordId, refreshKey) {
        runCatching { loadNativeProfileImage(context, userId, kind, recordId, "background") }.getOrNull()
    }
    if (bitmap != null) {
        Image(
            bitmap.asImageBitmap(),
            contentDescription = "تصویر پس‌زمینه",
            modifier = modifier.fillMaxSize().graphicsLayer(alpha = alpha),
            contentScale = ContentScale.Crop
        )
    }
}

@Composable
private fun rememberNativeDraftText(
    store: SecureSessionStore,
    userId: String,
    formKey: String,
    fieldKey: String,
    initialValue: String
): MutableState<String> {
    val storageKey = "$formKey:$fieldKey"
    val state = remember(userId, storageKey) {
        mutableStateOf(if (userId.isBlank()) initialValue else store.nativeDraft(userId, storageKey) ?: initialValue)
    }
    val lifecycleOwner = LocalLifecycleOwner.current
    LaunchedEffect(userId, storageKey) {
        if (userId.isNotBlank()) {
            var firstEmission = true
            snapshotFlow { state.value }.collect { value ->
                if (firstEmission) { firstEmission = false; return@collect }
                delay(180)
                if (state.value == value) {
                    store.setNativeDraft(userId, storageKey, value)
                    store.setNativeDraft(userId, "$formKey:_touched", "true")
                }
            }
        }
    }
    DisposableEffect(lifecycleOwner, userId, storageKey) {
        val observer = LifecycleEventObserver { _, event ->
            if (event == Lifecycle.Event.ON_STOP && userId.isNotBlank() && state.value != initialValue) {
                store.setNativeDraft(userId, storageKey, state.value)
                store.setNativeDraft(userId, "$formKey:_touched", "true")
            }
        }
        lifecycleOwner.lifecycle.addObserver(observer)
        onDispose { lifecycleOwner.lifecycle.removeObserver(observer) }
    }
    return state
}

@Composable
private fun rememberNativeDraftNullableText(
    store: SecureSessionStore,
    userId: String,
    formKey: String,
    fieldKey: String,
    initialValue: String?
): MutableState<String?> {
    val storageKey = "$formKey:$fieldKey"
    val state = remember(userId, storageKey) {
        mutableStateOf(if (userId.isBlank()) initialValue else store.nativeDraft(userId, storageKey) ?: initialValue)
    }
    LaunchedEffect(userId, storageKey) {
        if (userId.isNotBlank()) {
            var firstEmission = true
            snapshotFlow { state.value }.collect { value ->
                if (firstEmission) { firstEmission = false; return@collect }
                delay(180)
                if (state.value == value) {
                    if (value == null) store.clearNativeDraft(userId, storageKey)
                    else store.setNativeDraft(userId, storageKey, value)
                    store.setNativeDraft(userId, "$formKey:_touched", "true")
                }
            }
        }
    }
    val lifecycleOwner = LocalLifecycleOwner.current
    DisposableEffect(lifecycleOwner, userId, storageKey) {
        val observer = LifecycleEventObserver { _, event ->
            if (event == Lifecycle.Event.ON_STOP && userId.isNotBlank() && state.value != initialValue) {
                state.value?.let { store.setNativeDraft(userId, storageKey, it) }
                store.setNativeDraft(userId, "$formKey:_touched", "true")
            }
        }
        lifecycleOwner.lifecycle.addObserver(observer)
        onDispose { lifecycleOwner.lifecycle.removeObserver(observer) }
    }
    return state
}

@Composable
private fun rememberNativeDraftBoolean(
    store: SecureSessionStore,
    userId: String,
    formKey: String,
    fieldKey: String,
    initialValue: Boolean
): MutableState<Boolean> {
    val storageKey = "$formKey:$fieldKey"
    val state = remember(userId, storageKey) {
        mutableStateOf(if (userId.isBlank()) initialValue else store.nativeDraft(userId, storageKey)?.toBooleanStrictOrNull() ?: initialValue)
    }
    LaunchedEffect(userId, storageKey) {
        if (userId.isNotBlank()) {
            var firstEmission = true
            snapshotFlow { state.value }.collect { value ->
                if (firstEmission) { firstEmission = false; return@collect }
                delay(180)
                if (state.value == value) {
                    store.setNativeDraft(userId, storageKey, value.toString())
                    store.setNativeDraft(userId, "$formKey:_touched", "true")
                }
            }
        }
    }
    val lifecycleOwner = LocalLifecycleOwner.current
    DisposableEffect(lifecycleOwner, userId, storageKey) {
        val observer = LifecycleEventObserver { _, event ->
            if (event == Lifecycle.Event.ON_STOP && userId.isNotBlank() && state.value != initialValue) {
                store.setNativeDraft(userId, storageKey, state.value.toString())
                store.setNativeDraft(userId, "$formKey:_touched", "true")
            }
        }
        lifecycleOwner.lifecycle.addObserver(observer)
        onDispose { lifecycleOwner.lifecycle.removeObserver(observer) }
    }
    return state
}

internal fun nativeNotificationDestinationAllowed(accessProfile: String, requested: String): Boolean =
    accessProfile != "taj_operator" || requested == "taj" || requested.startsWith("taj.")

@Composable
private fun DevicePermissionRow(
    title: String,
    status: String,
    needsAction: Boolean,
    description: String,
    onSettings: () -> Unit
) {
    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-1", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
        Column(Modifier.fillMaxWidth().padding(10.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                Text(title, fontWeight = FontWeight.SemiBold)
                Text(status, color = if (needsAction) MaterialTheme.colorScheme.error else MaterialTheme.colorScheme.tertiary)
            }
            Text(description, style = MaterialTheme.typography.bodySmall)
            TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-2", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-2", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = onSettings) {
                Text(if (title == "رضایت همگام‌سازی" || title == "تکمیل راه‌اندازی دستگاه") "تکمیل داخل برنامه" else "برو به تنظیمات")
            }
        }
    }
}

@Composable
private fun AlfaDragonApp(api: ApiClient, store: SecureSessionStore, notificationModule: String?, notificationRecordType: String?, notificationRecordId: String?, authCallbackUrl: String?, onAuthCallbackHandled: () -> Unit, onNotificationHandled: () -> Unit, openSettings: (String) -> Unit) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    val lifecycleOwner = LocalLifecycleOwner.current
    var session by remember { mutableStateOf(store.readSession()) }
    var visualPhotoKind by remember { mutableStateOf("") }
    var visualPhotoTargetId by remember { mutableStateOf("") }
    var visualPhotoSlot by remember { mutableStateOf("profile") }
    var showVisualPhotoChoice by remember { mutableStateOf(false) }
    var visualPhotoRefresh by remember { mutableStateOf(0) }
    var visualPhotoMessage by remember { mutableStateOf("") }
    val visualPhotoPicker = rememberLauncherForActivityResult(ActivityResultContracts.GetContent()) { uri ->
        val userId = session?.userId.orEmpty()
        if (uri != null && userId.isNotBlank() && visualPhotoKind.isNotBlank() && visualPhotoTargetId.isNotBlank()) {
            runCatching { saveNativeProfileImage(context, userId, visualPhotoKind, visualPhotoTargetId, uri, visualPhotoSlot) }
                .onSuccess { visualPhotoRefresh++; visualPhotoMessage = "تصویر این بخش فقط روی همین دستگاه ذخیره شد." }
                .onFailure { visualPhotoMessage = it.message ?: "ذخیره تصویر ناموفق بود." }
        }
        visualPhotoKind = ""
        visualPhotoTargetId = ""
        visualPhotoSlot = "profile"
    }
    val requestNativeImage: (String, String) -> Unit = { kind, targetId ->
        visualPhotoKind = kind
        visualPhotoTargetId = targetId
        showVisualPhotoChoice = true
    }
    var email by remember { mutableStateOf(store.lastAuthEmail()) }
    var savedAccountEmail by remember { mutableStateOf(store.lastAuthEmail()) }
    var password by remember { mutableStateOf("") }
    var magicLinkMessage by remember { mutableStateOf("") }
    var passwordSetupMessage by remember { mutableStateOf("") }
    var showPasswordSetup by remember { mutableStateOf(false) }
    var newPassword by remember { mutableStateOf("") }
    var confirmNewPassword by remember { mutableStateOf("") }
    var currentModule by remember { mutableStateOf("home") }
    val tajVisualPrefs = remember { context.getSharedPreferences("alfa_dragon_taj_visual_v1", Context.MODE_PRIVATE) }
    var showTajVisualSettings by remember { mutableStateOf(false) }
    var showLayoutEditor by remember { mutableStateOf(false) }
    var layoutEditMode by remember { mutableStateOf(false) }
    var layoutRevision by remember { mutableStateOf(0) }
    var layoutTargetMenuExpanded by remember { mutableStateOf(false) }
    var layoutTarget by remember { mutableStateOf("home-taj") }
    var layoutWidth by remember { mutableStateOf(260f) }
    var layoutHeight by remember { mutableStateOf(154f) }
    var layoutOffsetX by remember { mutableStateOf(0f) }
    var layoutOffsetY by remember { mutableStateOf(0f) }
    val nativeLayoutPrefs = remember { context.getSharedPreferences("alfa_dragon_native_layout_v1", Context.MODE_PRIVATE) }
    fun loadLayoutTarget(key: String) {
        layoutTarget = key
        layoutWidth = nativeLayoutPrefs.getFloat("$key.width", 260f)
        layoutHeight = nativeLayoutPrefs.getFloat("$key.height", 154f)
        layoutOffsetX = nativeLayoutPrefs.getFloat("$key.x", 0f)
        layoutOffsetY = nativeLayoutPrefs.getFloat("$key.y", 0f)
    }
    fun saveLayoutTarget() {
        nativeLayoutPrefs.edit().putFloat("$layoutTarget.width", layoutWidth)
            .putFloat("$layoutTarget.height", layoutHeight)
            .putFloat("$layoutTarget.x", layoutOffsetX.coerceIn(-72f, 72f))
            .putFloat("$layoutTarget.y", layoutOffsetY.coerceIn(-72f, 72f)).apply()
        layoutRevision++
    }
    var tajVisualBackground by remember { mutableStateOf(tajVisualPrefs.getString("background", "#FF7417") ?: "#FF7417") }
    var tajVisualSilver by remember { mutableStateOf(tajVisualPrefs.getString("silver", "#777F89") ?: "#777F89") }
    var tajVisualFrame by remember { mutableStateOf(tajVisualPrefs.getString("frame", "#C5CDD5") ?: "#C5CDD5") }
    var tajVisualPink by remember { mutableStateOf(tajVisualPrefs.getString("pink", "#FF168D") ?: "#FF168D") }
    var tajVisualTextColor by remember { mutableStateOf(tajVisualPrefs.getString("text", "#FFFFFF") ?: "#FFFFFF") }
    var tajVisualTextOutline by remember { mutableStateOf(tajVisualPrefs.getString("text_outline", "#111111") ?: "#111111") }
    var tajVisualFont by remember { mutableStateOf(tajVisualPrefs.getString("font", "condensed") ?: "condensed") }
    var tajVisualOutline by remember { mutableStateOf(tajVisualPrefs.getString("outline", "thick") ?: "thick") }
    var tajVisualGlow by remember { mutableStateOf(tajVisualPrefs.getString("glow", "high") ?: "high") }
    var tajVisualMark by remember { mutableStateOf(tajVisualPrefs.getString("mark", "dragon") ?: "dragon") }
    fun persistTajVisualSettings() {
        tajVisualPrefs.edit().putString("background", tajVisualBackground).putString("silver", tajVisualSilver)
            .putString("frame", tajVisualFrame).putString("pink", tajVisualPink)
            .putString("text", tajVisualTextColor).putString("text_outline", tajVisualTextOutline)
            .putString("font", tajVisualFont).putString("outline", tajVisualOutline)
            .putString("glow", tajVisualGlow).putString("mark", tajVisualMark).apply()
    }
    val tajVisualScheme = AlfaDragonColors.copy(
        primary = Color(android.graphics.Color.parseColor(tajVisualPink)),
        secondary = Color(android.graphics.Color.parseColor(tajVisualSilver)),
        tertiary = Color(android.graphics.Color.parseColor(tajVisualPink)),
        background = Color(android.graphics.Color.parseColor(tajVisualBackground)),
        surface = Color(android.graphics.Color.parseColor(tajVisualSilver)),
        surfaceVariant = Color(android.graphics.Color.parseColor(tajVisualSilver)),
        outline = Color(android.graphics.Color.parseColor(tajVisualFrame)),
        onSurface = Color(android.graphics.Color.parseColor(tajVisualTextColor)),
        onSurfaceVariant = Color(android.graphics.Color.parseColor(tajVisualTextColor)),
        onPrimary = Color(android.graphics.Color.parseColor(tajVisualTextColor)),
        onSecondary = Color(android.graphics.Color.parseColor(tajVisualTextColor)),
        onTertiary = Color(android.graphics.Color.parseColor(tajVisualTextColor)),
        onBackground = Color(android.graphics.Color.parseColor(tajVisualTextColor))
    )

    var highlightedRecordId by remember { mutableStateOf<String?>(null) }
    var modules by remember { mutableStateOf<List<ModuleItem>>(emptyList()) }
    var workflows by remember { mutableStateOf<Map<String, JSONObject>>(emptyMap()) }
    var data by remember { mutableStateOf<Map<String, JSONArray>>(emptyMap()) }
    var tableErrors by remember { mutableStateOf<Map<String, String>>(emptyMap()) }
    var organizationId by remember { mutableStateOf<String?>(null) }
    var organizationRole by remember { mutableStateOf("member") }
    var accessProfile by remember { mutableStateOf("standard") }
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    var setupDialog by remember { mutableStateOf(false) }
    var notificationGranted by remember { mutableStateOf(notificationPermissionGranted(context)) }
    var backgroundRestricted by remember { mutableStateOf(DeviceBackgroundState.isBackgroundRestricted(context)) }
    var batteryOptimizationExempt by remember { mutableStateOf(DeviceBackgroundState.isIgnoringBatteryOptimizations(context)) }
    var showVisitDialog by remember { mutableStateOf(false) }
    var selectedCafe by remember { mutableStateOf<JSONObject?>(null) }
    var pendingInvoiceCafeId by remember { mutableStateOf<String?>(null) }
    var refreshToken by remember { mutableStateOf(0) }
    BackHandler(enabled = session != null && (currentModule != "home" || showVisitDialog)) {
        when {
            showVisitDialog -> {
                showVisitDialog = false
                store.setLastNativeDialog(session?.userId.orEmpty(), "taj.crm", null)
            }
            currentModule.contains(".") -> {
                currentModule = currentModule.substringBefore(".")
                session?.userId?.let { store.setLastModule(it, currentModule) }
                highlightedRecordId = null
            }
            currentModule in setOf("taj", "alfa", "growth", "smart") -> {
                currentModule = "home"
                session?.userId?.let { store.setLastModule(it, "home") }
            }
        }
    }


    LaunchedEffect(authCallbackUrl) {
        val callback = authCallbackUrl ?: return@LaunchedEffect
        busy = true
        error = ""
        try {
            val signedIn = api.completeMagicLink(callback)
            session = signedIn
            email = signedIn.email
            savedAccountEmail = signedIn.email
            password = ""
            showPasswordSetup = true
            passwordSetupMessage = "ورود ایمیلی تأیید شد. اکنون رمز اختصاصی خودت را بساز."
            currentModule = "home"
        } catch (e: Exception) {
            error = e.message ?: "تکمیل ورود ایمیلی ناموفق بود."
        } finally {
            onAuthCallbackHandled()
            busy = false
        }
    }

    val persistDeviceSetup: (String, Boolean) -> Unit = { userId, consent ->
        scope.launch {
            busy = true
            val firstDeviceSetup = !store.setupCompleted(userId)
            try {
                backgroundRestricted = DeviceBackgroundState.isBackgroundRestricted(context)
                batteryOptimizationExempt = DeviceBackgroundState.isIgnoringBatteryOptimizations(context)
                val status = when {
                    !consent -> "disabled"
                    backgroundRestricted -> "restricted"
                    else -> "not_configured"
                }
                // Persist server-side first; local consent never enables work before server read-back succeeds.
                api.registerDevice(
                    consent, true, status, notificationStatus(context),
                    backgroundRestricted, batteryOptimizationExempt
                )
                store.setBackgroundConsent(userId, consent)
                store.setSetupCompleted(userId, true)
                if (consent && !backgroundRestricted) {
                    if (!BackgroundSyncWorker.schedule(context)) throw IllegalStateException("اندروید ثبت اجرای دوره‌ای را تأیید نکرد.")
                    api.registerDevice(consent, true, "scheduled", notificationStatus(context), false, batteryOptimizationExempt)
                    setupDialog = false
                    if (firstDeviceSetup) {
                        currentModule = "home"
                        store.setLastModule(userId, "home")
                        highlightedRecordId = null
                    }
                    error = if (!notificationGranted) "همگام‌سازی پس‌زمینه فعال است؛ اعلان‌ها مجوز جداگانه و اختیاری دارند." else ""
                } else {
                    BackgroundSyncWorker.cancel(context)
                    setupDialog = consent && backgroundRestricted
                    error = if (consent && backgroundRestricted)
                        "رضایت این دستگاه ثبت شد؛ اما اندروید اجرای پس‌زمینه این برنامه را محدود کرده است. محدودیت را در تنظیمات برنامه رفع کن و سپس «بررسی دوباره» را بزن."
                    else ""
                    if (!consent) setupDialog = false
                }
            } catch (e: Exception) {
                BackgroundSyncWorker.cancel(context)
                error = e.message ?: "ثبت و تأیید تنظیمات این دستگاه در سرور ناموفق بود؛ اجرای پس‌زمینه فعال نشد."
                setupDialog = true
            } finally {
                busy = false
            }
        }
    }

    val notificationPermissionLauncher = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) {
        notificationGranted = notificationPermissionGranted(context)
        val currentUserId = session?.userId
        if (currentUserId != null && store.setupCompleted(currentUserId)) {
            scope.launch {
                runCatching {
                    val restricted = DeviceBackgroundState.isBackgroundRestricted(context)
                    backgroundRestricted = restricted
                    batteryOptimizationExempt = DeviceBackgroundState.isIgnoringBatteryOptimizations(context)
                    val consent = store.backgroundConsent(currentUserId)
                    val status = when { !consent -> "disabled"; restricted -> "restricted"; else -> "not_configured" }
                    api.registerDevice(consent, true, status, notificationStatus(context), restricted, batteryOptimizationExempt)
                    if (consent && !restricted) {
                        if (!BackgroundSyncWorker.schedule(context)) throw IllegalStateException("اندروید اجرای دوره‌ای را تأیید نکرد.")
                        api.registerDevice(consent, true, "scheduled", notificationStatus(context), false, batteryOptimizationExempt)
                    } else BackgroundSyncWorker.cancel(context)
                }.onFailure { BackgroundSyncWorker.cancel(context); error = it.message ?: "وضعیت مجوزهای این دستگاه ذخیره نشد." }
            }
        }
    }

    val activeSession = session
    DisposableEffect(lifecycleOwner, activeSession) {
        val observer = LifecycleEventObserver { _, event ->
            if (event == Lifecycle.Event.ON_RESUME && activeSession != null) {
                val permissionGranted = notificationPermissionGranted(context)
                val restricted = DeviceBackgroundState.isBackgroundRestricted(context)
                val batteryExempt = DeviceBackgroundState.isIgnoringBatteryOptimizations(context)
                notificationGranted = permissionGranted
                backgroundRestricted = restricted
                batteryOptimizationExempt = batteryExempt
                scope.launch {
                    val userId = activeSession.userId
                    val consent = store.backgroundConsent(userId)
                    val completed = store.setupCompleted(userId)
                    val status = when { restricted -> "restricted"; !completed -> null; !consent -> "disabled"; else -> "not_configured" }
                    try {
                        api.registerDevice(if (completed) consent else null, completed, status, notificationStatus(context), restricted, batteryExempt)
                        val effectiveConsent = store.backgroundConsent(userId)
                        val effectiveCompleted = store.setupCompleted(userId)
                        if (effectiveConsent && effectiveCompleted && !restricted) {
                            if (!BackgroundSyncWorker.schedule(context)) throw IllegalStateException("اندروید اجرای دوره‌ای را تأیید نکرد.")
                            api.registerDevice(true, true, "scheduled", notificationStatus(context), false, batteryExempt)
                            if (setupDialog) setupDialog = false
                            if (error.contains("محدودیت") || error.contains("مجوز اعلان")) error = ""
                        } else {
                            BackgroundSyncWorker.cancel(context)
                            if (effectiveConsent && restricted) error = "اندروید اجرای پس‌زمینه این دستگاه را محدود کرده است؛ از تنظیمات برنامه آن را رفع کن."
                        }
                    } catch (e: Exception) {
                        BackgroundSyncWorker.cancel(context)
                        error = e.message ?: "وضعیت این دستگاه با سرور همگام نشد؛ اجرای پس‌زمینه متوقف است."
                        setupDialog = true
                    }
                }
            }
        }
        lifecycleOwner.lifecycle.addObserver(observer)
        onDispose { lifecycleOwner.lifecycle.removeObserver(observer) }
    }

    LaunchedEffect(session?.userId) {
        val currentSession = session
        organizationId = null
        organizationRole = "member"
        accessProfile = "standard"
        data = emptyMap()
        modules = emptyList()
        if (currentSession == null) currentModule = "home"
        setupDialog = false
        if (currentSession != null) {
            busy = true
            error = ""
            try {
                val bootstrap = api.bootstrap()
                val rawModules = bootstrap.optJSONArray("modules") ?: JSONArray()
                modules = (0 until rawModules.length()).mapNotNull { index ->
                    val item = rawModules.optJSONObject(index) ?: return@mapNotNull null
                    val key = item.optString("module_key")
                    ModuleItem(key, item.optString("title", key), item.optString("parent_key").takeIf { it.isNotBlank() && it != "null" }, item.optInt("sort_order", 0))
                }
                val rawWorkflows = bootstrap.optJSONArray("workflows") ?: JSONArray()
                workflows = (0 until rawWorkflows.length()).mapNotNull { index ->
                    val item = rawWorkflows.optJSONObject(index) ?: return@mapNotNull null
                    val key = item.optString("module_key")
                    key.takeIf { it.isNotBlank() }?.let { it to item }
                }.toMap()
                val userId = currentSession.userId
                val consent = store.backgroundConsent(userId)
                val setupCompleted = store.setupCompleted(userId)
                val initialStatus = when { backgroundRestricted -> "restricted"; !setupCompleted -> null; !consent -> "disabled"; else -> "not_configured" }
                val device = api.registerDevice(
                    consent = if (setupCompleted) consent else null,
                    setupCompleted = setupCompleted,
                    backgroundStatus = initialStatus,
                    notificationPermission = notificationStatus(context),
                    backgroundRestricted = backgroundRestricted,
                    batteryOptimizationExempt = batteryOptimizationExempt
                )
                val effectiveSetupCompleted = store.setupCompleted(userId)
                val effectiveConsent = store.backgroundConsent(userId)
                // First run on each installation must present the device-specific setup prompt.
                // A prior server-side choice is restored if local preferences were lost.
                if (!effectiveSetupCompleted || (effectiveConsent && backgroundRestricted)) setupDialog = true
                val devices = device.optJSONArray("devices") ?: JSONArray()
                if (devices.length() > 0) {
                    val device = devices.optJSONObject(0)
                    organizationId = device?.optString("organization_id")
                    organizationRole = device?.optString("membership_role", "member") ?: "member"
                    accessProfile = device?.optString("access_profile", "standard") ?: "standard"
                }
                if (effectiveConsent && !backgroundRestricted && effectiveSetupCompleted) {
                    if (!BackgroundSyncWorker.schedule(context)) throw IllegalStateException("اندروید اجرای دوره‌ای را تأیید نکرد.")
                    api.registerDevice(true, true, "scheduled", notificationStatus(context), false, batteryOptimizationExempt)
                } else BackgroundSyncWorker.cancel(context)
                val savedDestination = store.lastModule(userId)
                    .takeIf { candidate -> candidate == "home" || modules.any { it.key == candidate } }
                    ?: "home"
                currentModule = if (
                    accessProfile == "taj_operator" &&
                    savedDestination !in setOf("home", "taj") &&
                    !savedDestination.startsWith("taj.")
                ) "home" else savedDestination
            } catch (e: Exception) {
                BackgroundSyncWorker.cancel(context)
                error = e.message ?: "بارگذاری اطلاعات اولیه ناموفق بود."
                setupDialog = true
            } finally {
                busy = false
            }
        }
    }

    LaunchedEffect(notificationModule, notificationRecordType, session?.userId, modules, accessProfile) {
        val userId = session?.userId ?: return@LaunchedEffect
        val requested = notificationModule ?: when {
            notificationRecordType?.contains("mission", ignoreCase = true) == true -> "taj.missions"
            notificationRecordType?.contains("follow", ignoreCase = true) == true -> "taj.actions"
            else -> null
        }
        // A TAJ-only operator must never enter another panel through a notification/deep link.
        val roleAllowsDestination = requested == null || nativeNotificationDestinationAllowed(accessProfile, requested)
        if (!roleAllowsDestination) {
            onNotificationHandled()
            return@LaunchedEffect
        }
        val destination = when {
            requested != null && modules.any { it.key == requested } -> requested
            requested == "taj.actions" && modules.any { it.key == "taj.crm" } -> "taj.crm"
            requested == "taj.missions" && modules.any { it.key == "taj.crm" } -> "taj.crm"
            else -> null
        }
        if (destination != null) {
            currentModule = destination
            store.setLastModule(userId, destination)
            highlightedRecordId = notificationRecordId
            if (destination == "taj.missions" && !notificationRecordId.isNullOrBlank()) {
                store.setLastNativeDialog(userId, "taj.missions", "detail")
                store.setLastNativeDialogPayload(userId, "taj.missions", notificationRecordId)
            }
            onNotificationHandled()
        }
    }

    LaunchedEffect(accessProfile, session?.userId, currentModule) {
        if (session != null && accessProfile == "taj_operator" &&
            currentModule !in setOf("home", "taj") && !currentModule.startsWith("taj.")
        ) {
            currentModule = "home"
            highlightedRecordId = null
        }
    }

    LaunchedEffect(session?.userId, currentModule, refreshToken) {
        val currentSession = session
        if (currentSession != null && currentModule.contains(".")) {
            busy = true
            error = ""
            data = emptyMap()
            tableErrors = emptyMap()
            val loadedErrors = linkedMapOf<String, String>()
            try {
                val tables = if (currentModule.startsWith("taj.")) tablesFor(currentModule) else {
                    val sourceTables = workflows[currentModule]?.optJSONArray("source_tables") ?: JSONArray()
                    (0 until sourceTables.length()).map { sourceTables.optString(it) }.filter { it.isNotBlank() }
                }
                val loaded = linkedMapOf<String, JSONArray>()
                for (table in tables) {
                    val result = runCatching {
                        if (currentModule.startsWith("taj.") && table != "generated_documents") {
                            api.readAll(currentModule, table, 500)
                        } else {
                            api.read(currentModule, table, 100)
                        }
                    }
                    result.onSuccess { loaded[table] = it }
                        .onFailure {
                            loadedErrors[table] = it.message ?: "خواندن جدول ناموفق بود."
                            if (table == tables.first()) throw it
                        }
                }
                data = loaded
                tableErrors = loadedErrors.toMap()
            } catch (e: Exception) {
                tableErrors = loadedErrors.toMap()
                error = e.message ?: "خواندن اطلاعات این بخش ناموفق بود."
            } finally {
                busy = false
            }
        }
    }

    if (session == null) {
        LoginScreen(
            email = email,
            password = password,
            busy = busy,
            error = error,
            info = magicLinkMessage,
            hasSavedAccountEmail = savedAccountEmail.isNotBlank(),
            onEmail = { email = it; magicLinkMessage = "" },
            onPassword = { password = it },
            onSendMagicLink = {
                scope.launch {
                    busy = true
                    error = ""
                    magicLinkMessage = ""
                    try {
                        api.sendMagicLink(email)
                        magicLinkMessage = "لینک ورود به $email ارسال شد. همان لینک را روی همین گوشی باز کن تا برنامه ادامه ورود را انجام دهد."
                    } catch (e: Exception) {
                        error = e.message ?: "ارسال مجیک‌لینک ناموفق بود."
                    } finally {
                        busy = false
                    }
                }
            },
            onPasswordLogin = {
                scope.launch {
                    busy = true
                    error = ""
                    try {
                        val signedIn = api.signIn(savedAccountEmail, password)
                        session = signedIn
                        email = signedIn.email
                        password = ""
                        currentModule = "home"
                    } catch (e: Exception) {
                        error = e.message ?: "ورود با رمز اختصاصی ناموفق بود."
                    } finally {
                        busy = false
                    }
                }
            }
        )
        return
    }

    MaterialTheme(
        colorScheme = if (currentModule.startsWith("taj")) tajVisualScheme else AlfaDragonColors,
        typography = if (currentModule.startsWith("taj")) MaterialTheme.typography.copy(
            bodyLarge = MaterialTheme.typography.bodyLarge.copy(fontFamily = FontFamily.SansSerif, fontWeight = if (tajVisualFont == "heavy") FontWeight.Black else FontWeight.Bold, letterSpacing = if (tajVisualFont == "condensed") (-0.65).sp else if (tajVisualFont == "classic") 0.1.sp else (-0.15).sp),
            bodyMedium = MaterialTheme.typography.bodyMedium.copy(fontFamily = FontFamily.SansSerif, letterSpacing = if (tajVisualFont == "condensed") (-0.65).sp else if (tajVisualFont == "classic") 0.1.sp else (-0.15).sp),
            titleLarge = MaterialTheme.typography.titleLarge.copy(fontFamily = FontFamily.SansSerif, fontWeight = if (tajVisualFont == "heavy") FontWeight.Black else FontWeight.Bold, letterSpacing = if (tajVisualFont == "condensed") (-0.75).sp else 0.sp),
            titleMedium = MaterialTheme.typography.titleMedium.copy(fontFamily = FontFamily.SansSerif, fontWeight = if (tajVisualFont == "heavy") FontWeight.Black else FontWeight.Bold, letterSpacing = if (tajVisualFont == "condensed") (-0.65).sp else 0.sp)
        ) else MaterialTheme.typography
    ) {
    CompositionLocalProvider(
        LocalNativeTextOutlineColor provides Color(android.graphics.Color.parseColor(tajVisualTextOutline)),
        LocalNativeFrameColor provides Color(android.graphics.Color.parseColor(tajVisualFrame)),
        LocalNativeLayoutEditMode provides layoutEditMode,
        LocalNativeLayoutRevision provides layoutRevision,
        LocalNativeLayoutScope provides currentModule
    ) {
    Column(modifier = Modifier.fillMaxSize()
        .shadow(if (currentModule.startsWith("taj") && tajVisualGlow == "high") 14.dp else if (currentModule.startsWith("taj") && tajVisualGlow == "medium") 8.dp else 3.dp, RoundedCornerShape(18.dp))
        .background(if (currentModule.startsWith("taj")) Brush.verticalGradient(listOf(Color.White, Color(android.graphics.Color.parseColor(tajVisualBackground)))) else Brush.verticalGradient(listOf(MaterialTheme.colorScheme.background, MaterialTheme.colorScheme.background)))
        .border(if (currentModule.startsWith("taj")) if (tajVisualOutline == "thick") 3.dp else if (tajVisualOutline == "medium") 2.dp else 1.dp else 0.dp, if (currentModule.startsWith("taj")) LocalNativeFrameColor.current else MaterialTheme.colorScheme.background, RoundedCornerShape(18.dp))
        .padding(16.dp)) {
        if (showPasswordSetup) {
            Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-2", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                Column(Modifier.fillMaxWidth().padding(14.dp)) {
                    Text("ساخت رمز اختصاصی", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                    Text("ورود ایمیلی تأیید شده است. رمز دلخواهت را بساز تا دفعات بعد فقط با رمز وارد شوی.", style = MaterialTheme.typography.bodySmall)
                    Spacer(Modifier.height(8.dp))
                    OutlinedTextField(value = newPassword, onValueChange = { newPassword = it }, label = { Text("رمز اختصاصی جدید (حداقل ۱۲ نویسه)") }, modifier = Modifier.fillMaxWidth(), singleLine = true, textStyle = TextStyle(textDirection = TextDirection.Ltr))
                    OutlinedTextField(value = confirmNewPassword, onValueChange = { confirmNewPassword = it }, label = { Text("تکرار رمز اختصاصی") }, modifier = Modifier.fillMaxWidth(), singleLine = true, textStyle = TextStyle(textDirection = TextDirection.Ltr))
                    if (passwordSetupMessage.isNotBlank()) Text(passwordSetupMessage, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.primary)
                    Button(
                        onClick = {
                            scope.launch {
                                busy = true
                                passwordSetupMessage = ""
                                try {
                                    api.setPassword(newPassword)
                                    newPassword = ""
                                    confirmNewPassword = ""
                                    showPasswordSetup = false
                                    passwordSetupMessage = "رمز اختصاصی با موفقیت ثبت شد."
                                } catch (e: Exception) {
                                    passwordSetupMessage = e.message ?: "ثبت رمز ناموفق بود."
                                } finally {
                                    busy = false
                                }
                            }
                        },
                        enabled = !busy && newPassword.length >= 12 && newPassword == confirmNewPassword,
                        modifier = Modifier.fillMaxWidth()
                    ) { Text(if (busy) "در حال ثبت…" else "ثبت رمز اختصاصی") }
                    NativeTajGoldAction("بعداً انجام می‌دهم", onClick = { showPasswordSetup = false })
                }
            }
            Spacer(Modifier.height(10.dp))
        }
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.SpaceBetween, modifier = Modifier.fillMaxWidth()) {
            Column(Modifier.weight(1f)) {
                Text("ALFA DRAGON", style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Bold)
                Text(session?.email.orEmpty(), style = MaterialTheme.typography.bodySmall)
            }
            if (currentModule != "home") NativeDeviceProfileImage(session?.userId.orEmpty(), "screen", currentModule, visualPhotoRefresh)
        }
        Column(verticalArrangement = Arrangement.spacedBy(6.dp), modifier = Modifier.fillMaxWidth()) {
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(7.dp)) {
                NativeBlackSilverAction("افزودن تصویر", onClick = { requestNativeImage("screen", currentModule) }, modifier = Modifier.weight(1f), layoutKey = "action-add-image")
                NativeBlackSilverAction("خروج", onClick = {
                    store.clearSession()
                    BackgroundSyncWorker.cancel(context)
                    session = null
                    modules = emptyList()
                    data = emptyMap()
                }, modifier = Modifier.weight(1f), layoutKey = "action-exit")
            }
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(7.dp)) {
                NativeBlackSilverAction("شخصی‌سازی ظاهری", onClick = { loadLayoutTarget(layoutTarget); showLayoutEditor = true }, modifier = Modifier.weight(1f), layoutKey = "action-appearance")
                NativeBlackSilverAction("تنظیم رمز", onClick = {
                    passwordSetupMessage = "رمز اختصاصی حداقل ۱۲ نویسه داشته باشد."
                    showPasswordSetup = true
                }, modifier = Modifier.weight(1f), layoutKey = "action-password")
            }
            if (layoutEditMode) NativeBlackSilverAction("پایان جابه‌جایی", onClick = { layoutEditMode = false }, modifier = Modifier.fillMaxWidth())
        }
        Spacer(Modifier.height(6.dp))
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.Start,
            verticalAlignment = Alignment.CenterVertically
        ) {
            NativeHeaderSquare("bell", Color(0xFFFFD166)) {
                if (modules.any { it.key == "taj.actions" }) {
                    currentModule = "taj.actions"
                    session?.userId?.let { store.setLastModule(it, "taj.actions") }
                    highlightedRecordId = null
                }
            }
            Spacer(Modifier.size(7.dp))
            NativeHeaderSquare("reticle", Color(0xFFFF3030)) {
                if (modules.any { it.key == "taj.missions" }) {
                    currentModule = "taj.missions"
                    session?.userId?.let { store.setLastModule(it, "taj.missions") }
                    highlightedRecordId = null
                }
            }
            Spacer(Modifier.size(7.dp))
            NativeHeaderSquare("←", Color.White, enabled = currentModule != "home") {
                when {
                    showVisitDialog -> {
                        showVisitDialog = false
                        store.setLastNativeDialog(session?.userId.orEmpty(), "taj.crm", null)
                    }
                    currentModule.contains(".") -> {
                        currentModule = currentModule.substringBefore(".")
                        session?.userId?.let { store.setLastModule(it, currentModule) }
                        highlightedRecordId = null
                    }
                    currentModule in setOf("taj", "alfa", "growth", "smart") -> {
                        currentModule = "home"
                        session?.userId?.let { store.setLastModule(it, "home") }
                        highlightedRecordId = null
                    }
                }
            }
        }
        Spacer(Modifier.height(10.dp))
        if (store.backgroundConsent(session?.userId.orEmpty()) && backgroundRestricted) {
            Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-3", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                Column(Modifier.padding(12.dp)) {
                    Text("اجرای پس‌زمینه این دستگاه محدود است.", fontWeight = FontWeight.SemiBold)
                    Text("وضعیت محدودیت پس‌زمینه در اندروید باید از تنظیمات خود برنامه اصلاح شود. اعلان‌ها مجوزی جداگانه و اختیاری دارند.")
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-4", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-3", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { openSettings("app") }) { Text("بازکردن تنظیمات برنامه") }
                }
            }
            Spacer(Modifier.height(8.dp))
        }
        if (error.isNotBlank()) {
            Text(error, color = MaterialTheme.colorScheme.error, modifier = Modifier.padding(vertical = 8.dp))
        }
        if (busy) {
            Box(Modifier.fillMaxWidth().padding(12.dp), contentAlignment = Alignment.Center) { CircularProgressIndicator() }
        }
        Box(Modifier.then(nativeLayoutModifier(context, "screen-$currentModule", layoutRevision, layoutEditMode)).weight(1f).fillMaxWidth()) {
        NativeDeviceBackgroundImage(session?.userId.orEmpty(), "screen", currentModule, visualPhotoRefresh, alpha = 0.14f)
        if (currentModule == "home") {
            NativeHomePortalScreen(
                modules = modules,
                accessProfile = accessProfile,
                layoutEditMode = layoutEditMode,
                layoutRevision = layoutRevision,
                userId = session?.userId.orEmpty(),
                visualPhotoRefresh = visualPhotoRefresh,
                onPickImage = requestNativeImage,
                onSelectRoot = { key ->
                currentModule = key
                store.setLastModule(session?.userId.orEmpty(), key)
            }
            )
        } else if (currentModule in setOf("taj", "alfa", "growth", "smart")) {
            NativeRootPanelScreen(
                rootKey = currentModule,
                modules = modules,
                layoutEditMode = layoutEditMode,
                layoutRevision = layoutRevision,
                userId = session?.userId.orEmpty(),
                visualPhotoRefresh = visualPhotoRefresh,
                visualPhotoMessage = visualPhotoMessage,
                onPickImage = requestNativeImage,
                onBack = {
                    currentModule = "home"
                    store.setLastModule(session?.userId.orEmpty(), "home")
                },
                onOpenModule = { module ->
                    currentModule = module.key
                    highlightedRecordId = null
                    store.setLastModule(session?.userId.orEmpty(), module.key)
                }
            )
        } else {
            when (currentModule) {
                "taj.crm" -> CrmNativeScreen(
                    organizationId = organizationId,
                    cafes = data["cafes"] ?: JSONArray(),
                    reports = data["visit_reports"] ?: JSONArray(),
                    dailyForms = data["operation_events"] ?: JSONArray(),
                    contacts = data["customer_contacts"] ?: JSONArray(),
                    store = store,
                    userId = session?.userId.orEmpty(),
                    api = api,
                    workflow = workflows["taj.crm"],
                    visualPhotoRefresh = visualPhotoRefresh,
                    visualPhotoMessage = visualPhotoMessage,
                    layoutEditMode = layoutEditMode,
                    layoutRevision = layoutRevision,
                    onPickImage = requestNativeImage,
                    onOpenRelated = { target ->
                        if (modules.any { it.key == target }) {
                            currentModule = target
                            highlightedRecordId = null
                            store.setLastModule(session?.userId.orEmpty(), target)
                        }
                    },
                    canCreateInvoice = accessProfile != "taj_operator" && organizationRole in setOf("owner", "admin"),
                    canManage = accessProfile != "taj_operator" && organizationRole in setOf("owner", "admin"),
                    canEditCustomerProfile = accessProfile != "taj_operator" && organizationRole in setOf("owner", "admin", "member"),
                    onNewStandalone = {
                        selectedCafe = null
                        store.setLastNativeDialog(session?.userId.orEmpty(), "taj.crm", "visit")
                        store.setLastNativeDialogPayload(session?.userId.orEmpty(), "taj.crm", "new")
                        showVisitDialog = true
                    },
                    onResumeDraft = {
                        val savedCafeId = store.lastNativeDialogPayload(session?.userId.orEmpty(), "taj.crm").orEmpty()
                        selectedCafe = (0 until (data["cafes"]?.length() ?: 0)).mapNotNull { data["cafes"]?.optJSONObject(it) }
                            .firstOrNull { it.optString("id") == savedCafeId }
                        store.setLastNativeDialog(session?.userId.orEmpty(), "taj.crm", "visit")
                        showVisitDialog = true
                    },
                    onVisitCafe = { cafe ->
                        selectedCafe = cafe
                        store.setLastNativeDialog(session?.userId.orEmpty(), "taj.crm", "visit")
                        store.setLastNativeDialogPayload(session?.userId.orEmpty(), "taj.crm", cafe.optString("id"))
                        showVisitDialog = true
                    },
                    onNewInvoice = { cafe ->
                        if (accessProfile != "taj_operator" && organizationRole in setOf("owner", "admin")) {
                            pendingInvoiceCafeId = cafe.optString("id").takeIf { it.isNotBlank() }
                            currentModule = "taj.sales"
                            session?.userId?.let { store.setLastModule(it, "taj.sales") }
                        } else error = "این نقش مجوز صدور فاکتور ندارد."
                    },
                    onRefresh = { refreshToken++ }
                )
                "taj.products" -> ProductsNativeScreen(
                    products = data["products"] ?: JSONArray(),
                    prices = data["product_price_versions"] ?: JSONArray(),
                    organizationId = organizationId,
                    canManage = accessProfile != "taj_operator" && organizationRole in setOf("owner", "admin"),
                    userId = session?.userId.orEmpty(),
                    store = store,
                    api = api,
                    workflow = workflows["taj.products"],
                    visualPhotoRefresh = visualPhotoRefresh,
                    visualPhotoMessage = visualPhotoMessage,
                    layoutEditMode = layoutEditMode,
                    layoutRevision = layoutRevision,
                    onPickImage = requestNativeImage,
                    onOpenRelated = { target ->
                        if (modules.any { it.key == target }) {
                            currentModule = target
                            highlightedRecordId = null
                            store.setLastModule(session?.userId.orEmpty(), target)
                        }
                    },
                    onRefresh = { refreshToken++ }
                )
                "taj.sales" -> SalesNativeScreen(
                    cafes = data["cafes"] ?: JSONArray(),
                    products = data["products"] ?: JSONArray(),
                    prices = data["product_price_versions"] ?: JSONArray(),
                    invoices = data["invoices"] ?: JSONArray(),
                    invoiceItems = data["invoice_items"] ?: JSONArray(),
                    organizationId = organizationId,
                    userId = session?.userId.orEmpty(),
                    store = store,
                    refreshKey = refreshToken,
                    canManage = accessProfile != "taj_operator" && organizationRole in setOf("owner", "admin"),
                    featuresReady = data.containsKey("taj_sales_targets") && data.containsKey("generated_documents"),
                    api = api,
                    workflow = workflows["taj.sales"],
                    onOpenRelated = { target ->
                        if (modules.any { it.key == target }) {
                            currentModule = target
                            highlightedRecordId = null
                            store.setLastModule(session?.userId.orEmpty(), target)
                        }
                    },
                    preselectedCafeId = pendingInvoiceCafeId,
                    onInvoiceFlowFinished = { pendingInvoiceCafeId = null },
                    onRefresh = { refreshToken++ }
                )
                "taj.missions" -> MissionsNativeScreen(
                    missions = data["operational_missions"] ?: JSONArray(),
                    dailyMissions = data["daily_missions"] ?: JSONArray(),
                    organizationId = organizationId,
                    territories = data["territories"] ?: JSONArray(),
                    requirements = data["mission_requirements"] ?: JSONArray(),
                    stops = data["mission_stops"] ?: JSONArray(),
                    cafes = data["cafes"] ?: JSONArray(),
                    contacts = data["customer_contacts"] ?: JSONArray(),
                    followups = data["customer_followups"] ?: JSONArray(),
                    events = data["operation_events"] ?: JSONArray(),
                    followupReminders = data["followup_notifications"] ?: JSONArray(),
                    tableErrors = tableErrors,
                    highlightMissionId = highlightedRecordId,
                    canManage = accessProfile != "taj_operator" && organizationRole in setOf("owner", "admin"),
                    store = store,
                    userId = session?.userId.orEmpty(),
                    api = api,
                    workflow = workflows["taj.missions"],
                    onOpenRelated = { target ->
                        if (modules.any { it.key == target }) {
                            currentModule = target
                            highlightedRecordId = null
                            store.setLastModule(session?.userId.orEmpty(), target)
                        }
                    },
                    onVisitCafe = { cafe ->
                        selectedCafe = cafe
                        currentModule = "taj.crm"
                        session?.userId?.let { store.setLastModule(it, "taj.crm") }
                        store.setLastNativeDialog(session?.userId.orEmpty(), "taj.crm", "visit")
                        store.setLastNativeDialogPayload(session?.userId.orEmpty(), "taj.crm", cafe.optString("id"))
                        showVisitDialog = true
                    },
                    onRefresh = { refreshToken++ }
                )
                "taj.reports" -> ReportsNativeScreen(
                    cafes = data["cafes"] ?: JSONArray(),
                    reports = data["visit_reports"] ?: JSONArray(),
                    invoices = data["invoices"] ?: JSONArray(),
                    followups = data["customer_followups"] ?: JSONArray(),
                    missions = data["operational_missions"] ?: JSONArray(),
                    tableErrors = tableErrors,
                    workflow = workflows["taj.reports"],
                    onOpenRelated = { target ->
                        if (modules.any { it.key == target }) {
                            currentModule = target
                            highlightedRecordId = null
                            store.setLastModule(session?.userId.orEmpty(), target)
                        }
                    },
                    store = store,
                    userId = session?.userId.orEmpty(),
                    onRefresh = { refreshToken++ }
                )
                "taj.actions" -> ActionsNativeScreen(
                    userId = session?.userId.orEmpty(),
                    store = store,
                    api = api,
                    canManageFollowups = (accessProfile == "taj_operator" && organizationRole in setOf("owner", "admin", "member")) || (accessProfile != "taj_operator" && organizationRole in setOf("owner", "admin")),
                    canManageMissions = accessProfile != "taj_operator" && organizationRole in setOf("owner", "admin"),
                    onRefresh = { refreshToken++ },
                    workflow = workflows["taj.actions"],
                    onOpenRelated = { target ->
                        if (modules.any { it.key == target }) {
                            currentModule = target
                            highlightedRecordId = null
                            store.setLastModule(session?.userId.orEmpty(), target)
                        }
                    },
                    cafes = data["cafes"] ?: JSONArray(),
                    contacts = data["customer_contacts"] ?: JSONArray(),
                    followups = data["customer_followups"] ?: JSONArray(),
                    missions = data["operational_missions"] ?: JSONArray(),
                    stops = data["mission_stops"] ?: JSONArray(),
                    notifications = data["notifications"] ?: JSONArray(),
                    followupReminders = data["followup_notifications"] ?: JSONArray(),
                    highlightRecordId = highlightedRecordId,
                    onOpenMission = { missionId ->
                        currentModule = "taj.missions"
                        highlightedRecordId = missionId
                        session?.userId?.let {
                            store.setLastModule(it, "taj.missions")
                            store.setLastNativeDialog(it, "taj.missions", "detail")
                            store.setLastNativeDialogPayload(it, "taj.missions", missionId)
                        }
                    }
                )
                else -> NativeWorkflowWorkspaceScreen(
                    moduleKey = currentModule,
                    moduleTitle = modules.firstOrNull { it.key == currentModule }?.title ?: moduleTitle(currentModule),
                    workflow = workflows[currentModule],
                    tables = data,
                    tableErrors = tableErrors,
                    api = api,
                    store = store,
                    userId = session?.userId.orEmpty(),
                    organizationId = organizationId,
                    onSaved = { refreshToken++ },
                    onBack = {
                        currentModule = currentModule.substringBefore(".")
                        session?.userId?.let { store.setLastModule(it, currentModule) }
                    }
                )
            }
        }
        }
        Spacer(Modifier.height(8.dp))
        NativeTajGoldAction("تنظیم همگام‌سازی این دستگاه", onClick = {
            backgroundRestricted = DeviceBackgroundState.isBackgroundRestricted(context)
            batteryOptimizationExempt = DeviceBackgroundState.isIgnoringBatteryOptimizations(context)
            notificationGranted = notificationPermissionGranted(context)
            setupDialog = true
        })
    }
    }


    }
    if (showLayoutEditor) {
        val layoutTargets = buildList {
            add("action-add-image" to "دکمه افزودن تصویر")
            add("action-exit" to "دکمه خروج")
            add("action-appearance" to "دکمه شخصی‌سازی ظاهری")
            add("action-password" to "دکمه تنظیم رمز")
            add("action-root-image" to "دکمه افزودن تصویر پنل")
            listOf("taj", "alfa", "growth", "smart").forEach { add("action-home-$it" to "دکمه تصویر کارت $it صفحه اصلی") }
            modules.filter { it.parent != null }.forEach { add("action-submodule-${it.key}" to "دکمه تصویر ${it.title}") }
            add("screen-home" to "صفحه اصلی")
            for (index in 1..28) add("activity-card-$index" to "کادر فرم و پنل $index")
            for (index in 1..27) add("workspace-card-$index" to "کادر داخلی زیرماژول $index")
            for (index in 1..2) add("daily-crm-card-$index" to "کادر فرم گزارش روزانه $index")
            for (index in 1..2) add("mission-planner-card-$index" to "کادر برنامه‌ریز مأموریت $index")
            for (index in 1..5) add("sales-archive-card-$index" to "کادر بایگانی فروش $index")
            for (index in 1..2) add("crm-calendar-card-$index" to "کادر تقویم CRM $index")
            for (index in 1..2) add("historical-form-card-$index" to "کادر فرم تاریخی $index")
            listOf("taj" to "TAJ", "alfa" to "ALFA", "growth" to "GROWTH", "smart" to "SMART").forEach { (key, title) ->
                add("home-$key" to "کارت $title در صفحه اصلی")
                add("root-$key" to "کارت $title در پنل داخلی")
            }
            modules.filter { it.parent != null }.forEach { add("submodule-${it.key}" to "کارت زیرماژول ${it.title}") }
            add("screen-$currentModule" to "صفحه اختصاصی ${moduleTitle(currentModule)}")
            val cafes = data["cafes"] ?: JSONArray()
            for (index in 0 until minOf(cafes.length(), 50)) {
                val cafe = cafes.optJSONObject(index) ?: continue
                add("customer-${cafe.optString("id")}" to "کارت مشتری • ${cafe.optString("name")}")
                add("action-customer-${cafe.optString("id")}" to "دکمه تصویر مشتری • ${cafe.optString("name")}")
            }
            val products = data["products"] ?: JSONArray()
            for (index in 0 until minOf(products.length(), 50)) {
                val product = products.optJSONObject(index) ?: continue
                add("product-${product.optString("id")}" to "کارت محصول • ${product.optString("name")}")
                add("action-product-${product.optString("id")}" to "دکمه تصویر محصول • ${product.optString("name")}")
            }
        }
        AlertDialog(
            onDismissRequest = { showLayoutEditor = false },
            title = { NativeDialogTitle("ویرایش چیدمان و اندازه اجزا") { showLayoutEditor = false } },
            text = {
                Column(Modifier.heightIn(max = 470.dp).verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(7.dp)) {
                    Box {
                        OutlinedButton(onClick = { layoutTargetMenuExpanded = true }, modifier = Modifier.fillMaxWidth()) {
                            Text(layoutTargets.firstOrNull { it.first == layoutTarget }?.second ?: layoutTarget, maxLines = 1)
                        }
                        DropdownMenu(expanded = layoutTargetMenuExpanded, onDismissRequest = { layoutTargetMenuExpanded = false }) {
                            layoutTargets.forEach { (key, label) ->
                                DropdownMenuItem(text = { Text(label) }, onClick = { loadLayoutTarget(key); layoutTargetMenuExpanded = false })
                            }
                        }
                    }
                    Text("عرض: ${layoutWidth.toInt()} dp")
                    Slider(value = layoutWidth, onValueChange = { layoutWidth = it }, valueRange = 90f..380f)
                    Text("ارتفاع: ${layoutHeight.toInt()} dp")
                    Slider(value = layoutHeight, onValueChange = { layoutHeight = it }, valueRange = 70f..360f)
                    Text("جابه‌جایی افقی: ${layoutOffsetX.toInt()} dp")
                    Slider(value = layoutOffsetX, onValueChange = { layoutOffsetX = it }, valueRange = -72f..72f)
                    Text("جابه‌جایی عمودی: ${layoutOffsetY.toInt()} dp")
                    Slider(value = layoutOffsetY, onValueChange = { layoutOffsetY = it }, valueRange = -72f..72f)
                    NativeBlackSilverAction("بازکردن تنظیمات رنگ و تایپوگرافی", onClick = {
                        saveLayoutTarget()
                        showLayoutEditor = false
                        showTajVisualSettings = true
                    }, modifier = Modifier.fillMaxWidth())
                    Text("پس از فعال‌سازی حالت ویرایش، بدنهٔ هر کارت یا دکمه را بکش تا جابه‌جا شود؛ دستگیرهٔ نقره‌ای گوشهٔ پایین‌راست را بکش تا طول و عرض آن تغییر کند. محدودهٔ حرکت برای جلوگیری از خارج‌شدن اجزا از صفحه محدود است.", style = MaterialTheme.typography.bodySmall)
                }
            },
            confirmButton = { Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-6", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { saveLayoutTarget(); showLayoutEditor = false }) { Text("ذخیره اندازه و جایگاه") } },
            dismissButton = {
                Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-7", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-4", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { saveLayoutTarget(); layoutEditMode = true; showLayoutEditor = false }) { Text("فعال‌سازی حالت کشیدن") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-8", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-5", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { layoutWidth = 260f; layoutHeight = 154f; layoutOffsetX = 0f; layoutOffsetY = 0f }) { Text("بازنشانی مقادیر") }
                }
            }
        )
    }
    if (showVisualPhotoChoice) {
        AlertDialog(
            onDismissRequest = { showVisualPhotoChoice = false },
            title = { NativeDialogTitle("نوع تصویر برای این کارت") { showVisualPhotoChoice = false } },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(9.dp)) {
                    NativeImageChoiceRow("اعمال تصویر پروفایل") {
                        visualPhotoSlot = "profile"
                        showVisualPhotoChoice = false
                        visualPhotoPicker.launch("image/*")
                    }
                    NativeImageChoiceRow("اعمال تصویر پس‌زمینه") {
                        visualPhotoSlot = "background"
                        showVisualPhotoChoice = false
                        visualPhotoPicker.launch("image/*")
                    }
                }
            },
            confirmButton = { TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-9", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-6", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { showVisualPhotoChoice = false }) { Text("انصراف") } },
            dismissButton = {}
        )
    }
    if (showTajVisualSettings) {
        AlertDialog(
            onDismissRequest = { showTajVisualSettings = false },
            title = { NativeDialogTitle("شخصی‌سازی ظاهر TAJ 🐉") { showTajVisualSettings = false } },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                    Text("پس‌زمینه: $tajVisualBackground")
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-10", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-7", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { val options = listOf("#FFFFFF", "#F5F1EA", "#FFD0A3", "#FF9B35", "#FF7417", "#C94E16"); tajVisualBackground = options[(options.indexOf(tajVisualBackground) + 1) % options.size]; persistTajVisualSettings() }) { Text("تغییر طیف پس‌زمینه") }
                    Text("سطح کارت نقره‌ای: $tajVisualSilver")
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-11", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-8", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { val options = listOf("#E8EDF2", "#DCE8EF", "#C8C9CE", "#AEB7C1", "#777F89"); tajVisualSilver = options[(options.indexOf(tajVisualSilver) + 1) % options.size]; persistTajVisualSettings() }) { Text("تغییر طیف نقره‌ای") }
                    Text("قاب: $tajVisualFrame")
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-12", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-9", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { val options = listOf("#C5CDD5", "#111111", "#FF168D", "#FFD166", "#FFFFFF", "#777F89"); tajVisualFrame = options[(options.indexOf(tajVisualFrame) + 1) % options.size]; persistTajVisualSettings() }) { Text("تغییر رنگ قاب") }
                    Text("هاله / درخشش: $tajVisualPink")
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-13", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-10", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { val options = listOf("#FF36C7", "#FF168D", "#D85C9B", "#FFA6D8", "#D000A8"); tajVisualPink = options[(options.indexOf(tajVisualPink) + 1) % options.size]; persistTajVisualSettings() }) { Text("تغییر رنگ هاله") }
                    Text("رنگ متن: $tajVisualTextColor")
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-14", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-11", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { val options = listOf("#FFFFFF", "#111111", "#222222", "#FFD166", "#FF7417", "#65CFF2"); tajVisualTextColor = options[(options.indexOf(tajVisualTextColor) + 1) % options.size]; persistTajVisualSettings() }) { Text("تغییر رنگ متن") }
                    Text("رنگ دورخط حروف: $tajVisualTextOutline")
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-15", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-12", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { val options = listOf("#111111", "#FFFFFF", "#FF168D", "#C5CDD5", "#FF7417"); tajVisualTextOutline = options[(options.indexOf(tajVisualTextOutline) + 1) % options.size]; persistTajVisualSettings() }) { Text("تغییر رنگ دورخط حروف") }
                    Text("فونت: $tajVisualFont • ضخامت دورخط: $tajVisualOutline")
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-16", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-13", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { tajVisualFont = if (tajVisualFont == "condensed") "heavy" else if (tajVisualFont == "heavy") "modern" else if (tajVisualFont == "modern") "classic" else "condensed"; persistTajVisualSettings() }) { Text("تغییر حالت فونت") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-17", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-14", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { tajVisualOutline = if (tajVisualOutline == "thin") "medium" else if (tajVisualOutline == "medium") "thick" else "thin"; persistTajVisualSettings() }) { Text("تغییر ضخامت دورخط") }
                    Text("شدت نئون: $tajVisualGlow • نشان: $tajVisualMark")
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-18", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-15", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { tajVisualGlow = if (tajVisualGlow == "low") "medium" else if (tajVisualGlow == "medium") "high" else "low"; persistTajVisualSettings() }) { Text("تغییر شدت نئون") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-19", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-16", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { tajVisualMark = if (tajVisualMark == "dragon") "monogram" else if (tajVisualMark == "monogram") "geometric" else "dragon"; persistTajVisualSettings() }) { Text("تغییر نشان") }
                }
            },
            confirmButton = { TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-20", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-17", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { persistTajVisualSettings(); showTajVisualSettings = false }) { Text("ذخیره و بستن") } },
            dismissButton = { TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-21", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-18", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                tajVisualBackground = "#FF7417"; tajVisualSilver = "#777F89"; tajVisualFrame = "#C5CDD5"; tajVisualPink = "#FF168D"
                tajVisualTextColor = "#FFFFFF"; tajVisualTextOutline = "#111111"
                tajVisualFont = "condensed"; tajVisualOutline = "thick"; tajVisualGlow = "high"; tajVisualMark = "dragon"
                persistTajVisualSettings()
            }) { Text("بازنشانی") } }
        )
    }
    if (setupDialog) {
        AlertDialog(
            onDismissRequest = { if (!busy) setupDialog = false },
            title = { NativeDialogTitle("تنظیمات اجرای پس‌زمینه این دستگاه") { if (!busy) setupDialog = false } },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Text("دستگاه: ${Build.MANUFACTURER} ${Build.MODEL}")
                    Text("شناسه نصب همین دستگاه: ${store.deviceIdentity().take(8)}")
                    DevicePermissionRow("اجرای پس‌زمینه", if (backgroundRestricted) "محدود" else "محدودیت سیستمی گزارش نشده", backgroundRestricted, "برای بررسی تنظیمات باتری و اجرای پس‌زمینه همین برنامه.") { openSettings("background") }
                    DevicePermissionRow("محدودیت پس‌زمینه", if (backgroundRestricted) "فعال" else "غیرفعال", backgroundRestricted, "این وضعیت از خود Android خوانده می‌شود.") { openSettings("background") }
                    DevicePermissionRow("بهینه‌سازی باتری", if (batteryOptimizationExempt) "مستثنا شده" else "مستثنا نشده؛ برای WorkManager الزامی نیست", !batteryOptimizationExempt, "این مورد اطلاعاتی است و به‌تنهایی شرط فعال‌سازی WorkManager نیست.") { openSettings("battery") }
                    DevicePermissionRow("اعلان‌ها", if (notificationGranted) "مجاز" else "غیرفعال؛ اختیاری", !notificationGranted, "مجوز اعلان مستقل از اجرای دوره‌ای پس‌زمینه است.") { openSettings("notifications") }
                    DevicePermissionRow("رضایت همگام‌سازی", if (store.backgroundConsent(session?.userId.orEmpty())) "ثبت شده" else "ثبت نشده", !store.backgroundConsent(session?.userId.orEmpty()), "این رضایت داخل ALFA DRAGON ثبت می‌شود، نه در تنظیمات Android.") { if (!busy) persistDeviceSetup(session?.userId.orEmpty(), true) }
                    DevicePermissionRow("تکمیل راه‌اندازی دستگاه", if (store.setupCompleted(session?.userId.orEmpty())) "تکمیل شده" else "ناقص", !store.setupCompleted(session?.userId.orEmpty()), "این مرحله داخل برنامه و با تأیید سرور تکمیل می‌شود.") { if (!busy) persistDeviceSetup(session?.userId.orEmpty(), true) }
                    Text("پس از بازگشت از تنظیمات، وضعیت‌ها دوباره از Android خوانده و با سرور همگام می‌شوند. WorkManager زمان اجرای دقیق را تضمین نمی‌کند.")
                    if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
                }
            },
            confirmButton = {
                Column(horizontalAlignment = Alignment.End) {
                    Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-22", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), enabled = !busy, onClick = {
                        val userId = session?.userId ?: return@Button
                        persistDeviceSetup(userId, true)
                    }) { Text(if (busy) "در حال ثبت..." else "تأیید رضایت و فعال‌سازی همین دستگاه") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-23", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-19", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), enabled = !busy && Build.VERSION.SDK_INT >= 33 && !notificationGranted, onClick = {
                        notificationPermissionLauncher.launch(Manifest.permission.POST_NOTIFICATIONS)
                    }) { Text("فعال‌کردن اعلان‌ها (اختیاری)") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-24", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-20", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), enabled = !busy && backgroundRestricted, onClick = { openSettings("background") }) { Text("رفع محدودیت در تنظیمات اندروید") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-25", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-21", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), enabled = !busy, onClick = {
                        backgroundRestricted = DeviceBackgroundState.isBackgroundRestricted(context)
                        batteryOptimizationExempt = DeviceBackgroundState.isIgnoringBatteryOptimizations(context)
                        notificationGranted = notificationPermissionGranted(context)
                        val userId = session?.userId ?: return@TextButton
                        val consent = store.backgroundConsent(userId)
                        scope.launch {
                            busy = true
                            try {
                                val status = when { !consent -> if (store.setupCompleted(userId)) "disabled" else "not_configured"; backgroundRestricted -> "restricted"; else -> "not_configured" }
                                api.registerDevice(consent, store.setupCompleted(userId), status, notificationStatus(context), backgroundRestricted, batteryOptimizationExempt)
                                if (consent && !backgroundRestricted) {
                                    if (!BackgroundSyncWorker.schedule(context)) throw IllegalStateException("اندروید اجرای دوره‌ای را تأیید نکرد.")
                                    api.registerDevice(consent, store.setupCompleted(userId), "scheduled", notificationStatus(context), false, batteryOptimizationExempt)
                                    setupDialog = false
                                    error = if (!notificationGranted) "همگام‌سازی فعال است؛ اعلان‌ها خاموش‌اند و این موضوع مانع اجرای Worker نیست." else ""
                                } else {
                                    BackgroundSyncWorker.cancel(context)
                                    error = if (consent && backgroundRestricted) "محدودیت هنوز برقرار است؛ اجرای پس‌زمینه فعال نشد." else ""
                                }
                            } catch (e: Exception) { BackgroundSyncWorker.cancel(context); error = e.message ?: "بررسی مجدد وضعیت دستگاه ناموفق بود." }
                            finally { busy = false }
                        }
                    }) { Text("بررسی دوباره وضعیت دستگاه") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-26", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-22", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), enabled = !busy, onClick = {
                        val userId = session?.userId ?: return@TextButton
                        persistDeviceSetup(userId, false)
                    }) { Text("غیرفعال‌کردن همگام‌سازی این دستگاه") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-27", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-23", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { if (!busy) setupDialog = false }) { Text("بستن") }
                }
            },
            dismissButton = {}
        )
    }

    if (showVisitDialog) {
        NativeDailyCrmReportDialog(
            existingCafe = selectedCafe,
            organizationId = organizationId,
            store = store,
            userId = session?.userId.orEmpty(),
            territories = data["territories"] ?: JSONArray(),
            territoryNeighborhoods = data["territory_neighborhoods"] ?: JSONArray(),
            contacts = data["customer_contacts"] ?: JSONArray(),
            reports = data["visit_reports"] ?: JSONArray(),
            cafes = data["cafes"] ?: JSONArray(),
            api = api,
            onDismiss = {
                showVisitDialog = false
                store.setLastNativeDialog(session?.userId.orEmpty(), "taj.crm", null)
            },
            onSaved = {
                store.clearNativeDrafts(session?.userId.orEmpty(), "visit:")
                store.setLastNativeDialog(session?.userId.orEmpty(), "taj.crm", null)
                store.setLastNativeDialogPayload(session?.userId.orEmpty(), "taj.crm", null)
                showVisitDialog = false
                selectedCafe = null
                refreshToken++
            }
        )
    }
}

@Composable
private fun LoginScreen(
    email: String,
    password: String,
    busy: Boolean,
    error: String,
    info: String,
    hasSavedAccountEmail: Boolean,
    onEmail: (String) -> Unit,
    onPassword: (String) -> Unit,
    onSendMagicLink: () -> Unit,
    onPasswordLogin: () -> Unit
) {
    Column(
        modifier = Modifier.fillMaxSize().padding(24.dp).verticalScroll(rememberScrollState()),
        verticalArrangement = Arrangement.Center
    ) {
        NativeArtwork("login-future.svg", Modifier.fillMaxWidth().height(150.dp))
        Spacer(Modifier.height(8.dp))
        Text("ALFA DRAGON", style = MaterialTheme.typography.headlineMedium, fontWeight = FontWeight.Bold)
        Text("ورود امن به سامانه ALFA DRAGON", style = MaterialTheme.typography.titleMedium)
        Text("TAJ  •  ALFA  •  GROWTH  •  SMART", style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.primary, modifier = Modifier.padding(top = 6.dp))
        Spacer(Modifier.height(20.dp))
        Text("روش اول: ورود با مجیک‌لینک", fontWeight = FontWeight.SemiBold)
        Text("ایمیل را وارد کن؛ لینک یک‌بارمصرف به همان نشانی ارسال می‌شود و با بازکردنش به همین برنامه برمی‌گردی.", style = MaterialTheme.typography.bodySmall)
        OutlinedTextField(value = email, onValueChange = onEmail, label = { Text("ایمیل حساب") }, modifier = Modifier.fillMaxWidth(), singleLine = true, enabled = !busy, textStyle = TextStyle(textDirection = TextDirection.Ltr))
        Spacer(Modifier.height(8.dp))
        Button(onClick = onSendMagicLink, enabled = !busy && email.contains("@") && email.contains("."), modifier = Modifier.fillMaxWidth()) {
            Text(if (busy) "در حال ارسال لینک…" else "ارسال مجیک‌لینک")
        }
        if (info.isNotBlank()) Text(info, color = MaterialTheme.colorScheme.primary, modifier = Modifier.padding(top = 8.dp))
        Spacer(Modifier.height(20.dp))
        Text("روش دوم: ورود فقط با رمز اختصاصی", fontWeight = FontWeight.SemiBold)
        Text(if (hasSavedAccountEmail) "ایمیل حساب تأییدشده روی این دستگاه ذخیره شده است؛ برای ورود فقط رمز را وارد کن." else "برای اولین ورود روی این دستگاه، ابتدا با مجیک‌لینک وارد شو و رمز اختصاصی بساز.") 
        OutlinedTextField(value = password, onValueChange = onPassword, label = { Text("رمز اختصاصی") }, modifier = Modifier.fillMaxWidth(), singleLine = true, enabled = !busy, textStyle = TextStyle(textDirection = TextDirection.Ltr))
        Spacer(Modifier.height(8.dp))
        Button(onClick = onPasswordLogin, enabled = !busy && hasSavedAccountEmail && password.isNotBlank(), modifier = Modifier.fillMaxWidth()) {
            Text(if (busy) "در حال ورود…" else "ورود با رمز اختصاصی")
        }
        if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error, modifier = Modifier.padding(top = 12.dp))
        Text("رمز اختصاصی در حساب امن Supabase ذخیره می‌شود؛ با رمز Keystore متفاوت است.", style = MaterialTheme.typography.bodySmall, modifier = Modifier.padding(top = 18.dp))
    }
}


@Composable
internal fun NativeTajGoldAction(
    label: String,
    onClick: () -> Unit,
    enabled: Boolean = true,
    modifier: Modifier = Modifier,
    layoutKey: String? = null
) {
    val context = LocalContext.current
    val layoutModifier = nativeLayoutModifier(
        context,
        layoutKey ?: "gold-button-${LocalNativeLayoutScope.current}-${label.hashCode()}",
        LocalNativeLayoutRevision.current,
        LocalNativeLayoutEditMode.current
    )
    Button(
        onClick = onClick,
        enabled = enabled,
        modifier = modifier.then(layoutModifier)
            .nativePressFeedback()
            .shadow(
                9.dp,
                RoundedCornerShape(10.dp),
                ambientColor = Color(0xFFFF168D),
                spotColor = Color(0xFFFF7417)
            )
            .border(2.dp, LocalNativeFrameColor.current, RoundedCornerShape(10.dp)),
        shape = RoundedCornerShape(10.dp),
        colors = ButtonDefaults.buttonColors(
            containerColor = Color(0xFFD9B66D),
            contentColor = Color.White,
            disabledContainerColor = Color(0xFFB9A77F),
            disabledContentColor = Color.White.copy(alpha = 0.72f)
        )
    ) {
        Box(contentAlignment = Alignment.Center) {
            Text(
                label,
                color = LocalNativeTextOutlineColor.current,
                style = MaterialTheme.typography.labelMedium.copy(
                    drawStyle = Stroke(width = 2.8f),
                    fontWeight = FontWeight.Black
                )
            )
            Text(
                label,
                color = MaterialTheme.colorScheme.onSurface,
                style = MaterialTheme.typography.labelMedium.copy(fontWeight = FontWeight.Bold)
            )
        }
    }
}

@Composable
internal fun NativeBlackSilverAction(
    label: String,
    onClick: () -> Unit,
    enabled: Boolean = true,
    modifier: Modifier = Modifier,
    layoutKey: String? = null
) {
    val context = LocalContext.current
    val layoutModifier = nativeLayoutModifier(
        context,
        layoutKey ?: "black-button-${LocalNativeLayoutScope.current}-${label.hashCode()}",
        LocalNativeLayoutRevision.current,
        LocalNativeLayoutEditMode.current
    )
    Button(
        onClick = onClick,
        enabled = enabled,
        modifier = modifier.then(layoutModifier).nativePressFeedback().border(1.4.dp, LocalNativeFrameColor.current, RoundedCornerShape(11.dp)),
        shape = RoundedCornerShape(11.dp),
        colors = ButtonDefaults.buttonColors(
            containerColor = Color(0xFF050505), contentColor = Color.White,
            disabledContainerColor = Color(0xFF303030), disabledContentColor = Color.White.copy(alpha = 0.65f)
        )
    ) { Text(label, color = Color.White, fontWeight = FontWeight.SemiBold, maxLines = 1) }
}

@Composable
internal fun NativeImageChoiceRow(label: String, onClick: () -> Unit) {
    Row(
        Modifier.fillMaxWidth().clip(RoundedCornerShape(10.dp))
            .background(Brush.verticalGradient(listOf(Color(0xFF202020), Color(0xFF050505))))
            .border(1.dp, Color(0xFFC5CDD5), RoundedCornerShape(10.dp))
            .clickable(onClick = onClick).padding(horizontal = 14.dp, vertical = 15.dp),
        horizontalArrangement = Arrangement.End, verticalAlignment = Alignment.CenterVertically
    ) { Text(label, color = Color.White, fontWeight = FontWeight.SemiBold) }
}

@Composable
private fun NativeSpecializedWorkflowNavigator(
    moduleKey: String,
    workflow: JSONObject?,
    store: SecureSessionStore?,
    userId: String,
    onOpenRelated: (String) -> Unit
) {
    val body = workflow?.optJSONObject("workflow") ?: JSONObject()
    val specialized = body.optJSONObject("specialized_flow") ?: JSONObject()
    val execution = specialized.optJSONArray("execution_sequence") ?: JSONArray()
    val stages = body.optJSONArray("stages")?.takeIf { it.length() > 0 } ?: JSONArray().apply {
        for (index in 0 until execution.length()) {
            val label = execution.optString(index)
            if (label.isNotBlank()) put(JSONObject().put("id", "sequence_${index + 1}").put("label", label))
        }
    }
    if (stages.length() == 0) return
    var selected by remember(moduleKey, userId, workflow?.optInt("workflow_version", 0)) {
        mutableStateOf(store?.nativeDraft(userId, "workflow-stage:$moduleKey")?.toIntOrNull()?.coerceAtLeast(0) ?: 0)
    }
    LaunchedEffect(selected, moduleKey, userId) {
        if (store != null && userId.isNotBlank()) store.setNativeDraft(userId, "workflow-stage:$moduleKey", selected.toString())
    }
    val index = selected.coerceIn(0, stages.length() - 1)
    val current = stages.optJSONObject(index) ?: JSONObject()
    val label = current.optString("label", current.optString("id", "مرحله ${index + 1}"))
    val related = specialized.optJSONArray("related_modules") ?: JSONArray()
    val relatedTargets = (0 until related.length()).map { related.optString(it) }
        .filter { it.isNotBlank() && it != moduleKey }.distinct()

    Column(
        Modifier.fillMaxWidth().padding(bottom = 5.dp)
            .shadow(
                13.dp,
                RoundedCornerShape(14.dp),
                ambientColor = Color(0xFFFF168D),
                spotColor = Color(0xFFFF7417)
            )
            .border(3.dp, Brush.linearGradient(listOf(Color(0xFFFF168D), Color(0xFFFF7417))), RoundedCornerShape(14.dp))
            .border(1.5.dp, Color(0xFF111111), RoundedCornerShape(14.dp))
            .background(
                Brush.linearGradient(listOf(Color(0xFFFFE6EC), Color(0xFFFFD7B5), Color(0xFFFFF0D8))),
                RoundedCornerShape(14.dp)
            )
            .padding(horizontal = 9.dp, vertical = 7.dp),
        verticalArrangement = Arrangement.spacedBy(5.dp)
    ) {
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
            Text("▤ گردش‌کار اختصاصی", color = Color(0xFF171717), fontWeight = FontWeight.Black, style = MaterialTheme.typography.labelLarge)
            Text("مرحله ${index + 1} از ${stages.length()}", color = Color(0xFF303030), style = MaterialTheme.typography.labelSmall)
        }
        Box(Modifier.fillMaxWidth().height(4.dp).background(Color(0xFFFFC1D8), RoundedCornerShape(99.dp))) {
            Box(
                Modifier.fillMaxWidth((index + 1).toFloat() / stages.length().toFloat())
                    .height(4.dp)
                    .background(Brush.horizontalGradient(listOf(Color(0xFFFF168D), Color(0xFFFF7417))), RoundedCornerShape(99.dp))
            )
        }
        LazyRow(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
            items(stages.length()) { stageIndex ->
                val stage = stages.optJSONObject(stageIndex) ?: JSONObject()
                val stageLabel = stage.optString("label", stage.optString("id", "مرحله ${stageIndex + 1}"))
                val active = stageIndex == index
                Card(
                    Modifier.clickable { selected = stageIndex }
                        .shadow(4.dp, RoundedCornerShape(9.dp))
                        .border(1.5.dp, Color(0xFF111111), RoundedCornerShape(9.dp))
                ) {
                    Column(
                        Modifier.background(
                            if (active) Brush.verticalGradient(listOf(Color(0xFFFFD98A), Color(0xFFFFB8D0)))
                            else Brush.verticalGradient(listOf(Color(0xFFF2E5C8), Color(0xFFE0E2E5)))
                        ).padding(horizontal = 9.dp, vertical = 5.dp),
                        verticalArrangement = Arrangement.spacedBy(1.dp)
                    ) {
                        Text("مرحله ${stageIndex + 1}", color = Color(0xFF292929), style = MaterialTheme.typography.labelSmall)
                        Text(stageLabel, color = Color(0xFF111111), style = MaterialTheme.typography.labelMedium, fontWeight = FontWeight.Bold)
                    }
                }
            }
        }
        Text(label, color = Color(0xFF161616), style = MaterialTheme.typography.titleSmall, fontWeight = FontWeight.Black)
        if (relatedTargets.isNotEmpty()) {
            LazyRow(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                items(relatedTargets) { target ->
                    NativeTajGoldAction(
                        label = "↗ ${moduleTitle(target)}",
                        onClick = { onOpenRelated(target) }
                    )
                }
            }
        }
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
            NativeTajGoldAction("→ قبلی", onClick = { selected = (index - 1).coerceAtLeast(0) }, enabled = index > 0)
            NativeTajGoldAction("بعدی ←", onClick = { selected = (index + 1).coerceAtMost(stages.length() - 1) }, enabled = index < stages.length() - 1)
        }
    }
}

@Composable
private fun CrmNativeScreen(
    organizationId: String?,
    cafes: JSONArray,
    reports: JSONArray,
    dailyForms: JSONArray,
    contacts: JSONArray,
    store: SecureSessionStore,
    userId: String,
    api: ApiClient,
    workflow: JSONObject?,
    onOpenRelated: (String) -> Unit,
    visualPhotoRefresh: Int,
    visualPhotoMessage: String,
    layoutEditMode: Boolean,
    layoutRevision: Int,
    onPickImage: (String, String) -> Unit,
    canCreateInvoice: Boolean,
    canManage: Boolean,
    canEditCustomerProfile: Boolean,
    onNewStandalone: () -> Unit,
    onResumeDraft: () -> Unit,
    onVisitCafe: (JSONObject) -> Unit,
    onNewInvoice: (JSONObject) -> Unit,
    onRefresh: () -> Unit
) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    var showCustomerCreateDialog by remember { mutableStateOf(false) }
    var showCustomerListDialog by remember { mutableStateOf(false) }
    val customerCreateDraftKey = "customer-create:"
    var newCafeName by rememberNativeDraftText(store, userId, customerCreateDraftKey, "name", "")
    var newCafePhone by rememberNativeDraftText(store, userId, customerCreateDraftKey, "phone", "")
    var newCafeNeighborhood by rememberNativeDraftText(store, userId, customerCreateDraftKey, "neighborhood", "")
    var newCafeAddress by rememberNativeDraftText(store, userId, customerCreateDraftKey, "address", "")
    var newCafeCity by rememberNativeDraftText(store, userId, customerCreateDraftKey, "city", "تهران")
    var newCafeMonthly by rememberNativeDraftText(store, userId, customerCreateDraftKey, "monthly_consumption_kg", "")
    var newCafeSupplier by rememberNativeDraftText(store, userId, customerCreateDraftKey, "current_supplier", "")
    var newCafeNeeds by rememberNativeDraftText(store, userId, customerCreateDraftKey, "needs_summary", "")
    var newCafeNotes by rememberNativeDraftText(store, userId, customerCreateDraftKey, "notes", "")
    var newManagerName by rememberNativeDraftText(store, userId, customerCreateDraftKey, "manager_name", "")
    var newManagerRole by rememberNativeDraftText(store, userId, customerCreateDraftKey, "manager_role", "")
    var newManagerPhone by rememberNativeDraftText(store, userId, customerCreateDraftKey, "manager_phone", "")
    var newManagerNotes by rememberNativeDraftText(store, userId, customerCreateDraftKey, "manager_notes", "")
    var customerCreateBusy by remember { mutableStateOf(false) }
    var customerCreateError by remember { mutableStateOf("") }
    var showManualIdentityDialog by remember { mutableStateOf(false) }
    var manualIdentityCandidates by remember { mutableStateOf(emptyList<JSONObject>()) }
    var selectedManualIdentityIndex by remember { mutableStateOf(0) }
    var rejectedManualIdentityQuery by remember { mutableStateOf("") }
    LaunchedEffect(userId) {
        if (userId.isNotBlank() && store.lastNativeDialog(userId, "taj.crm") == "customer_create") {
            showCustomerCreateDialog = true
        }
    }
    var pendingCrmPdf by remember { mutableStateOf<NativePdfDownload?>(null) }
    var crmPdfStatus by remember { mutableStateOf("") }
    var crmPdfSaving by remember { mutableStateOf(false) }
    val createCrmPdfLauncher = rememberLauncherForActivityResult(ActivityResultContracts.CreateDocument("application/pdf")) { uri ->
        val pending = pendingCrmPdf
        if (uri == null) {
            crmPdfStatus = "ذخیره PDF لغو شد."
            pendingCrmPdf = null
        } else if (pending != null) {
            crmPdfSaving = true
            scope.launch {
                try {
                    downloadPdfToUri(context, pending.signedUrl, uri)
                    crmPdfStatus = "PDF گزارش روزانه ذخیره شد."
                } catch (e: Exception) {
                    crmPdfStatus = "ذخیره PDF ناموفق بود: ${e.message ?: "خطای نامشخص"}"
                } finally {
                    pendingCrmPdf = null
                    crmPdfSaving = false
                }
            }
        }
    }
    fun requestCrmDayPdf(fromDateIso: String, toDateIso: String) {
        if (organizationId.isNullOrBlank()) { crmPdfStatus = "سازمان فعال مشخص نیست."; return }
        crmPdfStatus = if (fromDateIso == toDateIso) "در حال تولید PDF گزارش روزانه…" else "در حال تولید PDF گزارش‌های بازه انتخابی…"
        scope.launch {
            try {
                val request = api.rpc("request_taj_crm_report_pdf", JSONObject()
                    .put("p_organization_id", organizationId)
                    .put("p_from_date", fromDateIso)
                    .put("p_to_date", toDateIso)
                    .put("p_confirm", true))
                val documentId = request.optString("document_id").ifBlank { request.optString("id") }
                if (documentId.isBlank()) throw IllegalStateException("شناسه سند PDF از سرور برنگشت.")
                var document: JSONObject? = null
                for (attempt in 0 until 90) {
                    val result = api.read("taj.crm", "generated_documents", 1, JSONObject().put("id", documentId))
                    document = result.optJSONObject(0)
                    when (document?.optString("status")) {
                        "ready" -> break
                        "failed" -> throw IllegalStateException(document?.optString("error_message")?.ifBlank { "ساخت PDF گزارش روزانه ناموفق بود." } ?: "ساخت PDF گزارش روزانه ناموفق بود.")
                    }
                    delay(1000)
                }
                if (document?.optString("status") != "ready") throw IllegalStateException("PDF گزارش روزانه هنوز آماده نشده است.")
                val signed = api.edgeFunction("taj-pdf-worker", JSONObject().put("action", "signed_url").put("document_id", documentId))
                val url = signed.optString("signed_url")
                if (url.isBlank()) throw IllegalStateException("لینک امن PDF دریافت نشد.")
                pendingCrmPdf = NativePdfDownload(
                    signedUrl = url,
                    fileName = uniqueNativePdfFileName(document?.optString("file_name").orEmpty().ifBlank { "alfa-dragon-visit-report-$fromDateIso-$toDateIso.pdf" })
                )
                crmPdfStatus = "PDF آماده است؛ محل ذخیره را انتخاب کن."
                createCrmPdfLauncher.launch(pendingCrmPdf!!.fileName)
            } catch (e: Exception) {
                crmPdfStatus = e.message ?: "ساخت PDF گزارش روزانه ناموفق بود."
            }
        }
    }
    var search by remember { mutableStateOf("") }
    var historySearch by remember { mutableStateOf("") }
    var historyMonth by remember { mutableStateOf("") }
    var historyVisitType by remember { mutableStateOf("") }
    var historyCooperation by remember { mutableStateOf("") }
    var historyStatus by remember { mutableStateOf("") }
    var historyGrade by remember { mutableStateOf("") }
    var historyRows by remember(userId) { mutableStateOf<List<JSONObject>?>(null) }
    var historyLoadError by remember(userId) { mutableStateOf("") }
    LaunchedEffect(userId) {
        try {
            val loaded = api.readAll("taj.crm", "visit_reports", 500, JSONObject())
            historyRows = (0 until loaded.length()).mapNotNull { loaded.optJSONObject(it) }
            historyLoadError = ""
        } catch (e: Exception) {
            historyRows = null
            historyLoadError = e.message ?: "تاریخچه کامل در دسترس نیست؛ داده‌های بارگذاری‌شده نمایش داده می‌شوند."
        }
    }
    val cafeList = (0 until cafes.length()).mapNotNull { cafes.optJSONObject(it) }
    fun normalizeManualCafeIdentity(value: String): String =
        normalizeArea(value).replace(Regex("[\\p{Punct}،؛؟!…ـ]"), "").replace(Regex("\\s+"), "")
    fun manualCafeNameMatches(query: String, candidate: String): Boolean {
        val left = normalizeManualCafeIdentity(query)
        val right = normalizeManualCafeIdentity(candidate)
        if (left.length < 3 || right.isBlank()) return false
        if (left == right) return true
        if (left.length > right.length + 1 || right.length > left.length + 1) return false
        var i = 0
        var j = 0
        var edits = 0
        while (i < left.length && j < right.length) {
            if (left[i] == right[j]) { i++; j++; continue }
            edits++
            if (edits > 1) return false
            if (left.length > right.length) i++
            else if (right.length > left.length) j++
            else { i++; j++ }
        }
        if (i < left.length || j < right.length) edits++
        return edits <= 1
    }
    var editingProfile by remember(userId) { mutableStateOf<JSONObject?>(null) }
    var editingProfileStatus by remember(userId) { mutableStateOf<String?>(null) }
    var selectedProfile by remember(userId, cafes) {
        mutableStateOf(
            if (store.lastNativeDialog(userId, "taj.crm") == "customer_profile") {
                val id = store.lastNativeDialogPayload(userId, "taj.crm")
                cafeList.firstOrNull { it.optString("id") == id }
            } else null
        )
    }
    LaunchedEffect(userId, cafes) {
        if (store.lastNativeDialog(userId, "taj.crm") == "customer_edit") {
            val id = store.lastNativeDialogPayload(userId, "taj.crm")
            editingProfile = cafeList.firstOrNull { it.optString("id") == id }
            editingProfileStatus = id?.let { store.nativeDraft(userId, "customer-profile:${it}::cooperation_status") }
        }
    }
    val reportList = (historyRows ?: (0 until reports.length()).mapNotNull { reports.optJSONObject(it) })
        .sortedByDescending { it.optString("visit_date") }
    fun reportJalaliMonth(report: JSONObject): String = runCatching {
        val date = LocalDate.parse(report.optString("visit_date").take(10))
        JalaliCalendar.fromGregorian(date).take(7)
    }.getOrDefault("بدون تاریخ")
    fun reportValues(key: String): List<Pair<String, String>> = listOf("همه" to "") + reportList
        .map { it.optString(key).trim() }.filter { it.isNotBlank() }.distinct().sorted().map { it to it }
    val monthOptions = listOf("همه ماه‌ها" to "") + reportList.map(::reportJalaliMonth).distinct().sortedDescending().map { it to it }
    val filteredReports = reportList.filter { report ->
        val term = historySearch.trim()
        val textMatch = term.isBlank() || listOf("cafe_name_snapshot", "manager_name_snapshot", "phone_snapshot", "address_snapshot", "needs_snapshot", "report_text", "territory_name_snapshot").any { key -> report.optString(key).contains(term, ignoreCase = true) }
        textMatch && (historyMonth.isBlank() || reportJalaliMonth(report) == historyMonth) &&
            (historyVisitType.isBlank() || report.optString("visit_type") == historyVisitType) &&
            (historyCooperation.isBlank() || report.optString("cooperation_status") == historyCooperation) &&
            (historyStatus.isBlank() || report.optString("status") == historyStatus) &&
            (historyGrade.isBlank() || report.optString("cafe_grade_snapshot") == historyGrade)
    }
    val filteredCafes = cafeList.filter {
        val term = search.trim()
        term.isBlank() || listOf("name","phone","neighborhood","address").any { key -> it.optString(key).contains(term, ignoreCase = true) }
    }
    var expandedReportId by remember(reportList.firstOrNull()?.optString("id")) {
        mutableStateOf(reportList.firstOrNull()?.optString("id"))
    }
    val monthlyReports = filteredReports.groupBy(::reportJalaliMonth).toSortedMap(compareByDescending { it })
    Column(Modifier.fillMaxSize()) {
        NativeSpecializedWorkflowNavigator("taj.crm", workflow, store, userId, onOpenRelated)
        Text("مشتریان و گزارش‌های ویزیت", style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Bold)
        Text("پرونده مشتری: ${cafes.length()} • گزارش ویزیت: ${reports.length()}", style = MaterialTheme.typography.bodySmall)
        if (visualPhotoMessage.isNotBlank()) Text(visualPhotoMessage, style = MaterialTheme.typography.labelSmall)
        Spacer(Modifier.height(8.dp))
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            Button(onClick = {
                customerCreateError = ""
                store.setLastNativeDialog(userId, "taj.crm", "customer_create")
                showCustomerCreateDialog = true
            }, modifier = Modifier.weight(1f)) { Text("ثبت پروفایل مشتری جدید") }
            OutlinedButton(onClick = { showCustomerListDialog = true }, modifier = Modifier.weight(1f)) { Text("مشاهده لیست مشتریان") }
        }
        Button(onClick = onNewStandalone, modifier = Modifier.fillMaxWidth()) { Text("ثبت گزارش ویزیت — فرم دو‌بخشی") }
        val todayIso = LocalDate.now(ZoneId.of("Asia/Tehran")).toString()
        val dailyDraft = store.nativeDraft(userId, "taj-daily-form:$todayIso")
        val hasVisitDraft = store.hasNativeDraft(userId, "visit:")
        if (!dailyDraft.isNullOrBlank() || hasVisitDraft) {
            val dailyDraftCount = runCatching { JSONObject(dailyDraft ?: "{}").optJSONArray("rows")?.length() ?: 0 }.getOrDefault(0)
            val draftDate = JalaliCalendar.fromGregorian(LocalDate.now(ZoneId.of("Asia/Tehran")))
            TextButton(onClick = onResumeDraft, modifier = Modifier.fillMaxWidth()) {
                Text("پیش‌نویس فرم روزانه • $dailyDraftCount ردیف • $draftDate")
            }
        }
        OutlinedTextField(search, { search = it }, label = { Text("جست‌وجوی مشتری، تلفن یا محله") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
        LazyColumn(verticalArrangement = Arrangement.spacedBy(8.dp)) {
            item { Text("پرونده مشتریان", fontWeight = FontWeight.SemiBold) }
            items(filteredCafes.chunked(2)) { cafePair ->
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.Top) {
                    cafePair.forEach { cafe ->
                        Card(Modifier.then(nativeLayoutModifier(context, "customer-${cafe.optString("id")}", layoutRevision, layoutEditMode)).weight(1f).clickable {
                            selectedProfile = cafe
                            store.setLastNativeDialog(userId, "taj.crm", "customer_profile")
                            store.setLastNativeDialogPayload(userId, "taj.crm", cafe.optString("id"))
                        }) {
                            Box(Modifier.fillMaxWidth()) {
                                NativeDeviceBackgroundImage(userId, "customer", cafe.optString("id"), visualPhotoRefresh, alpha = 0.22f, modifier = Modifier.matchParentSize())
                                Column(Modifier.fillMaxWidth().padding(8.dp), verticalArrangement = Arrangement.spacedBy(5.dp)) {
                                Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                                    NativeDeviceProfileImage(userId, "customer", cafe.optString("id"), visualPhotoRefresh)
                                    Column(Modifier.weight(1f)) {
                                        Text(cafe.optString("name", "مشتری بدون نام"), fontWeight = FontWeight.SemiBold, maxLines = 2)
                                        Text(cafe.optString("phone", "تلفن ثبت نشده"), style = MaterialTheme.typography.bodySmall, maxLines = 2)
                                    }
                                }
                                Text("محدوده: " + cafe.optString("area").ifBlank { cafe.optString("neighborhood", "ثبت نشده") }, style = MaterialTheme.typography.bodySmall, maxLines = 2)
                                Text("لاین/نیاز: " + cafe.optString("needs_summary", "ثبت نشده"), style = MaterialTheme.typography.bodySmall, maxLines = 2)
                                Text("شناسه: " + cafe.optString("cafe_code").ifBlank { cafe.optString("id").take(8) }, style = MaterialTheme.typography.labelSmall)
                                val profileStatus = cafe.optString("status").lowercase()
                                val operationalStatus = cafe.optString("cooperation_status").lowercase()
                                val statusKey = when {
                                    profileStatus in setOf("inactive", "archived") || operationalStatus == "temporarily_paused" -> "inactive"
                                    operationalStatus == "active" -> "active"
                                    profileStatus == "prospect" || operationalStatus in setOf("negotiation", "near_purchase", "unsuccessful") -> "semi"
                                    else -> "active"
                                }
                                NativeCustomerStatusButtons(statusKey, enabled = canEditCustomerProfile) { requestedStatus ->
                                    showCustomerListDialog = false
                                    editingProfile = cafe
                                    editingProfileStatus = requestedStatus
                                    store.setNativeDraft(userId, "customer-profile:${cafe.optString("id")}::cooperation_status", requestedStatus)
                                    store.setNativeDraft(userId, "customer-profile:${cafe.optString("id")}::_touched", "true")
                                    store.setLastNativeDialog(userId, "taj.crm", "customer_edit")
                                    store.setLastNativeDialogPayload(userId, "taj.crm", cafe.optString("id"))
                                }
                                NativeBlackSilverAction("＋ تصویر", onClick = { onPickImage("customer", cafe.optString("id")) }, modifier = Modifier.fillMaxWidth(), layoutKey = "action-customer-${cafe.optString("id")}")
                                }
                            }
                        }
                    }
                    if (cafePair.size == 1) Spacer(Modifier.weight(1f))
                }
            }
            item {
                NativeCrmCalendar(
                    dailyForms = dailyForms,
                    reports = reportList,
                    store = store,
                    userId = userId,
                    organizationId = organizationId,
                    canManage = canManage,
                    api = api,
                    onResumeDraft = onResumeDraft,
                    onRefresh = onRefresh,
                    onRequestPdf = { fromDate, toDate -> requestCrmDayPdf(fromDate, toDate) }
                )
            }
            if (crmPdfStatus.isNotBlank()) {
                item { Text(if (crmPdfSaving) "در حال ذخیره PDF…" else crmPdfStatus, style = MaterialTheme.typography.bodySmall) }
            }
        }
    }
    if (showCustomerListDialog) {
        AlertDialog(
            onDismissRequest = { showCustomerListDialog = false },
            title = { Text("لیست مشتریان TAJ") },
            text = {
                Column(Modifier.height(480.dp).verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                    filteredCafes.forEach { cafe ->
                        Card(Modifier.fillMaxWidth().clickable {
                            selectedProfile = cafe
                            showCustomerListDialog = false
                            store.setLastNativeDialog(userId, "taj.crm", "customer_profile")
                            store.setLastNativeDialogPayload(userId, "taj.crm", cafe.optString("id"))
                        }) {
                            Column(Modifier.padding(10.dp)) {
                                Text(cafe.optString("name", "مشتری بدون نام"), fontWeight = FontWeight.SemiBold)
                                Text("تماس: " + cafe.optString("phone").ifBlank { "ثبت نشده" }, style = MaterialTheme.typography.bodySmall)
                                Text("نشانی: " + cafe.optString("address").ifBlank { "ثبت نشده" }, style = MaterialTheme.typography.bodySmall)
                                val profileStatus = cafe.optString("status").lowercase()
                                val operationalStatus = cafe.optString("cooperation_status").lowercase()
                                val statusKey = when {
                                    profileStatus in setOf("inactive", "archived") || operationalStatus == "temporarily_paused" -> "inactive"
                                    operationalStatus == "active" -> "active"
                                    profileStatus == "prospect" || operationalStatus in setOf("negotiation", "near_purchase", "unsuccessful") -> "semi"
                                    else -> "active"
                                }
                                NativeCustomerStatusButtons(statusKey, enabled = canEditCustomerProfile) { requestedStatus ->
                                    showCustomerListDialog = false
                                    editingProfile = cafe
                                    editingProfileStatus = requestedStatus
                                    store.setNativeDraft(userId, "customer-profile:${cafe.optString("id")}::cooperation_status", requestedStatus)
                                    store.setNativeDraft(userId, "customer-profile:${cafe.optString("id")}::_touched", "true")
                                    store.setLastNativeDialog(userId, "taj.crm", "customer_edit")
                                    store.setLastNativeDialogPayload(userId, "taj.crm", cafe.optString("id"))
                                }
                            }
                        }
                    }
                    if (filteredCafes.isEmpty()) Text("مشتری‌ای با این جست‌وجو پیدا نشد.")
                }
            },
            confirmButton = { TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-36", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-25", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { showCustomerListDialog = false }) { Text("بستن") } }
        )
    }
    if (showCustomerCreateDialog) {
        AlertDialog(
            onDismissRequest = {
                if (!customerCreateBusy) {
                    showCustomerCreateDialog = false
                    store.setLastNativeDialog(userId, "taj.crm", null)
                }
            },
            title = { Text("ثبت پروفایل مشتری جدید") },
            text = {
                Column(Modifier.height(520.dp).verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                    OutlinedTextField(newCafeName, { newCafeName = it }, label = { Text("نام کافه / مشتری *") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                    OutlinedTextField(newCafePhone, { newCafePhone = it }, label = { Text("شماره تماس کافه") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                    OutlinedTextField(newCafeNeighborhood, { newCafeNeighborhood = it }, label = { Text("محله / محدوده") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                    OutlinedTextField(newCafeAddress, { newCafeAddress = it }, label = { Text("آدرس کامل") }, modifier = Modifier.fillMaxWidth(), minLines = 2)
                    OutlinedTextField(newCafeCity, { newCafeCity = it }, label = { Text("شهر") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                    OutlinedTextField(newCafeMonthly, { newCafeMonthly = it }, label = { Text("مصرف ماهانه (کیلوگرم)") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                    if (newCafeMonthly.isNotBlank() && (parseNativeDecimal(newCafeMonthly)?.let { it >= java.math.BigDecimal.ZERO } != true)) Text("مصرف ماهانه باید عدد نامنفی باشد.", color = MaterialTheme.colorScheme.error, style = MaterialTheme.typography.bodySmall)
                    OutlinedTextField(newCafeSupplier, { newCafeSupplier = it }, label = { Text("تأمین‌کننده فعلی") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                    OutlinedTextField(newCafeNeeds, { newCafeNeeds = it }, label = { Text("نیازها و لاین مصرفی") }, modifier = Modifier.fillMaxWidth(), minLines = 2)
                    OutlinedTextField(newCafeNotes, { newCafeNotes = it }, label = { Text("توضیحات پرونده") }, modifier = Modifier.fillMaxWidth(), minLines = 2)
                    Text("اطلاعات مدیر / مخاطب اصلی", fontWeight = FontWeight.SemiBold)
                    OutlinedTextField(newManagerName, { newManagerName = it }, label = { Text("نام مدیر") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                    OutlinedTextField(newManagerRole, { newManagerRole = it }, label = { Text("سمت") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                    OutlinedTextField(newManagerPhone, { newManagerPhone = it }, label = { Text("شماره مدیر") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                    OutlinedTextField(newManagerNotes, { newManagerNotes = it }, label = { Text("توضیحات مخاطب") }, modifier = Modifier.fillMaxWidth(), minLines = 2)
                    if (customerCreateError.isNotBlank()) Text(customerCreateError, color = MaterialTheme.colorScheme.error, style = MaterialTheme.typography.bodySmall)
                }
            },
            confirmButton = {
                Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-37", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), 
                    enabled = !customerCreateBusy && canEditCustomerProfile && newCafeName.isNotBlank() &&
                        (newCafeMonthly.isBlank() || (parseNativeDecimal(newCafeMonthly)?.let { it >= java.math.BigDecimal.ZERO } == true)),
                    onClick = {
                        val identityQuery = normalizeManualCafeIdentity(newCafeName)
                        if (identityQuery.isNotBlank() && identityQuery != rejectedManualIdentityQuery) {
                            val matches = cafeList.filter { manualCafeNameMatches(newCafeName, it.optString("name")) }
                                .distinctBy { it.optString("id") }.take(12)
                            if (matches.isNotEmpty()) {
                                manualIdentityCandidates = matches
                                selectedManualIdentityIndex = 0
                                showManualIdentityDialog = true
                                customerCreateError = ""
                                return@Button
                            }
                        }
                        customerCreateBusy = true
                        customerCreateError = ""
                        scope.launch {
                            try {
                                val org = organizationId?.takeIf { it.isNotBlank() } ?: throw IllegalStateException("سازمان فعال در دسترس نیست.")
                                val session = api.validSession()
                                if (session.userId != userId) throw IllegalStateException("نشست کاربر با فرم تطبیق ندارد.")
                                val monthly = parseNativeDecimal(newCafeMonthly)
                                val cafe = JSONObject()
                                    .put("name", newCafeName.trim())
                                    .put("phone", newCafePhone.trim().ifBlank { JSONObject.NULL })
                                    .put("neighborhood", newCafeNeighborhood.trim().ifBlank { JSONObject.NULL })
                                    .put("address", newCafeAddress.trim().ifBlank { JSONObject.NULL })
                                    .put("city", newCafeCity.trim().ifBlank { "تهران" })
                                    .put("monthly_consumption_kg", monthly ?: JSONObject.NULL)
                                    .put("current_supplier", newCafeSupplier.trim().ifBlank { JSONObject.NULL })
                                    .put("needs_summary", newCafeNeeds.trim().ifBlank { JSONObject.NULL })
                                    .put("notes", newCafeNotes.trim().ifBlank { JSONObject.NULL })
                                    .put("cooperation_status", "negotiation")
                                val contact = if (newManagerName.isNotBlank()) JSONObject()
                                    .put("full_name", newManagerName.trim())
                                    .put("role_title", newManagerRole.trim().ifBlank { JSONObject.NULL })
                                    .put("phone", newManagerPhone.trim().ifBlank { JSONObject.NULL })
                                    .put("contact_role", "purchasing")
                                    .put("is_decision_maker", true)
                                    .put("notes", newManagerNotes.trim().ifBlank { JSONObject.NULL })
                                else JSONObject.NULL
                                val result = api.rpc("alfa_dragon_create_customer_profile", JSONObject()
                                    .put("p_organization_id", org).put("p_cafe", cafe).put("p_contact", contact))
                                val savedCafeId = result.optString("cafe_id")
                                if (!result.optBoolean("saved") || savedCafeId.isBlank()) {
                                    throw IllegalStateException("ثبت پروفایل از سمت سرور تأیید نشد.")
                                }
                                val savedCafeRows = api.read("taj.crm", "cafes", 1, JSONObject().put("id", savedCafeId).put("organization_id", org))
                                val savedCafe = savedCafeRows.optJSONObject(0)
                                    ?: throw IllegalStateException("ثبت پروفایل پاسخ داده شد، اما بازخوانی پرونده مشتری تأیید نشد.")
                                if (savedCafe.optString("name").trim() != newCafeName.trim()) {
                                    throw IllegalStateException("نام پرونده مشتری پس از ثبت با مقدار تأییدشده تطبیق ندارد.")
                                }
                                if (newManagerName.isNotBlank()) {
                                    val savedContacts = api.readAll("taj.crm", "customer_contacts", 20, JSONObject().put("cafe_id", savedCafeId))
                                    val contactVerified = (0 until savedContacts.length()).mapNotNull { savedContacts.optJSONObject(it) }
                                        .any { it.optString("full_name").trim() == newManagerName.trim() &&
                                            (newManagerPhone.isBlank() || it.optString("phone").trim() == newManagerPhone.trim()) }
                                    if (!contactVerified) throw IllegalStateException("پرونده مشتری ثبت شد، اما بازخوانی مخاطب اصلی تأیید نشد.")
                                }
                                onRefresh()
                                showCustomerCreateDialog = false
                                store.setLastNativeDialog(userId, "taj.crm", null)
                                showCustomerListDialog = true
                                rejectedManualIdentityQuery = ""
                                newCafeName = ""; newCafePhone = ""; newCafeNeighborhood = ""; newCafeAddress = ""
                                newCafeCity = "تهران"; newCafeMonthly = ""; newCafeSupplier = ""; newCafeNeeds = ""; newCafeNotes = ""
                                newManagerName = ""; newManagerRole = ""; newManagerPhone = ""; newManagerNotes = ""
                                kotlinx.coroutines.delay(250)
                                store.clearNativeDrafts(userId, customerCreateDraftKey)
                            } catch (e: Exception) {
                                customerCreateError = e.message ?: "ثبت پروفایل ناموفق بود."
                            } finally { customerCreateBusy = false }
                        }
                    }
                ) { Text(if (customerCreateBusy) "در حال ثبت…" else "ثبت نهایی پروفایل") }
            },
            dismissButton = {
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-38", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-26", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), enabled = !customerCreateBusy, onClick = {
                    showCustomerCreateDialog = false
                    store.setLastNativeDialog(userId, "taj.crm", null)
                }) { Text("بستن") }
            }
        )
    }
    if (showManualIdentityDialog) {
        val candidate = manualIdentityCandidates.getOrNull(selectedManualIdentityIndex)
        val candidateContacts = candidate?.let { cafe ->
            (0 until contacts.length()).mapNotNull { contacts.optJSONObject(it) }
                .filter { it.optString("cafe_id") == cafe.optString("id") }
        }.orEmpty()
        val manager = candidateContacts.firstOrNull { it.optBoolean("is_primary", false) } ?: candidateContacts.firstOrNull()
        val numbers = (listOf(candidate?.optString("phone").orEmpty()) + candidateContacts.map { it.optString("phone") })
            .filter { it.isNotBlank() }.distinct()
        AlertDialog(
            onDismissRequest = {},
            title = { Text(if (candidate != null) "آیا منظورتان کافه ${candidate.optString("name")} است؟" else "تأیید هویت کافه") },
            text = {
                Column(Modifier.heightIn(max = 420.dp).verticalScroll(rememberScrollState())) {
                    if (manualIdentityCandidates.size > 1) {
                        Text("چند کافه با نام مشابه پیدا شد؛ شناسه درست را انتخاب کن.")
                        manualIdentityCandidates.forEachIndexed { index, cafe ->
                            TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-39", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-27", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { selectedManualIdentityIndex = index }) {
                                Text((if (index == selectedManualIdentityIndex) "● " else "○ ") + cafe.optString("name") + " • " + cafe.optString("cafe_code", cafe.optString("id")))
                            }
                        }
                    }
                    if (candidate != null) {
                        Text("شناسه مشتری: ${candidate.optString("cafe_code").ifBlank { candidate.optString("id") }}")
                        Text("نام کافه: ${candidate.optString("name")}")
                        Text("نام مدیر: ${manager?.optString("full_name").orEmpty().ifBlank { "ثبت نشده" }}")
                        Text("آدرس: ${candidate.optString("address").ifBlank { "ثبت نشده" }}")
                        Text("شماره‌های تماس: ${numbers.joinToString("، ").ifBlank { "ثبت نشده" }}")
                        Text("لاین مصرفی: ${candidate.optString("needs_summary").ifBlank { "ثبت نشده" }}")
                        Text("مصرف ماهانه: ${candidate.optString("monthly_consumption_kg").ifBlank { "ثبت نشده" }} کیلوگرم")
                        Text("تأمین‌کننده فعلی: ${candidate.optString("current_supplier").ifBlank { "ثبت نشده" }}")
                    }
                }
            },
            confirmButton = {
                Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-40", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), enabled = candidate != null, onClick = {
                    val cafe = candidate ?: return@Button
                    showManualIdentityDialog = false
                    showCustomerCreateDialog = false
                    selectedProfile = cafe
                    store.setLastNativeDialog(userId, "taj.crm", "customer_profile")
                    store.setLastNativeDialogPayload(userId, "taj.crm", cafe.optString("id"))
                    customerCreateError = ""
                }) { Text("تأیید؛ همین کافه است") }
            },
            dismissButton = {
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-41", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-28", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    rejectedManualIdentityQuery = normalizeManualCafeIdentity(newCafeName)
                    showManualIdentityDialog = false
                    customerCreateError = "کافه مشابه پیدا شد؛ اگر مطمئنی کافه جدیدی است، دوباره «ثبت نهایی پروفایل» را بزن."
                }) { Text("عدم تأیید؛ کافه جدید است") }
            }
        )
    }
    selectedProfile?.let { cafe ->
        CustomerProfileDialog(
            cafe = cafe,
            reports = reportList,
            contacts = contacts,
            api = api,
            organizationId = organizationId,
            onRefresh = onRefresh,
            canCreateInvoice = canCreateInvoice,
            canEditCustomerProfile = canEditCustomerProfile,
            onEditProfile = {
                selectedProfile = null
                store.setLastNativeDialog(userId, "taj.crm", "customer_edit")
                store.setLastNativeDialogPayload(userId, "taj.crm", cafe.optString("id"))
                editingProfile = cafe
                editingProfileStatus = null
            },
            onDismiss = {
                selectedProfile = null
                store.setLastNativeDialog(userId, "taj.crm", null)
                store.setLastNativeDialogPayload(userId, "taj.crm", null)
            },
            onNewVisit = {
                selectedProfile = null
                store.setLastNativeDialog(userId, "taj.crm", null)
                store.setLastNativeDialogPayload(userId, "taj.crm", null)
                onVisitCafe(cafe)
            },
            onNewInvoice = {
                selectedProfile = null
                store.setLastNativeDialog(userId, "taj.crm", null)
                store.setLastNativeDialogPayload(userId, "taj.crm", null)
                onNewInvoice(cafe)
            }
        )
    }
    editingProfile?.let { cafe ->
        CustomerEditDialog(
            cafe = cafe,
            store = store,
            userId = userId,
            api = api,
            requestedCooperationStatus = editingProfileStatus,
            onDismiss = {
                editingProfile = null
                editingProfileStatus = null
                store.setLastNativeDialog(userId, "taj.crm", null)
                store.setLastNativeDialogPayload(userId, "taj.crm", null)
            },
            onSaved = {
                editingProfile = null
                editingProfileStatus = null
                store.setLastNativeDialog(userId, "taj.crm", null)
                store.setLastNativeDialogPayload(userId, "taj.crm", null)
                onRefresh()
            }
        )
    }
}


@Composable
private fun NativeCrmHistoryFilter(
    label: String,
    selectedValue: String,
    options: List<Pair<String, String>>,
    modifier: Modifier = Modifier,
    onSelect: (String) -> Unit
) {
    var expanded by remember(label) { mutableStateOf(false) }
    val selectedLabel = options.firstOrNull { it.second == selectedValue }?.first ?: label
    Box(modifier) {
        OutlinedButton(onClick = { expanded = true }, modifier = Modifier.fillMaxWidth()) {
            Text(if (selectedValue.isBlank()) label else selectedLabel, maxLines = 1)
        }
        DropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }) {
            options.forEach { (optionLabel, optionValue) ->
                DropdownMenuItem(text = { Text(optionLabel) }, onClick = { onSelect(optionValue); expanded = false })
            }
        }
    }
}


@Composable
internal fun NativeCustomerStatusButtons(
    selectedKey: String,
    enabled: Boolean = true,
    onSelect: (databaseStatus: String) -> Unit
) {
    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(5.dp)) {
        listOf(
            Triple("active", "فعال", Color(0xFF0B9B68)),
            Triple("semi", "نیمه‌فعال", Color(0xFFD59A00)),
            Triple("inactive", "غیرفعال", Color(0xFFC63848))
        ).forEach { (key, label, tint) ->
            val databaseStatus = when (key) {
                "active" -> "active"
                "semi" -> "negotiation"
                else -> "temporarily_paused"
            }
            if (selectedKey == key) {
                Button(
                    enabled = enabled,
                    onClick = { onSelect(databaseStatus) },
                    colors = androidx.compose.material3.ButtonDefaults.buttonColors(
                        containerColor = tint,
                        contentColor = Color.White
                    ),
                    modifier = Modifier.weight(1f).nativePressFeedback()
                ) { Text(label, maxLines = 1, softWrap = false, style = MaterialTheme.typography.labelSmall) }
            } else {
                OutlinedButton(
                    enabled = enabled,
                    onClick = { onSelect(databaseStatus) },
                    modifier = Modifier.weight(1f).nativePressFeedback()
                ) { Text(label, color = tint, maxLines = 1, softWrap = false, style = MaterialTheme.typography.labelSmall) }
            }
        }
    }
}

@Composable
private fun CustomerEditDialog(
    cafe: JSONObject,
    store: SecureSessionStore,
    userId: String,
    api: ApiClient,
    requestedCooperationStatus: String? = null,
    onDismiss: () -> Unit,
    onSaved: () -> Unit
) {
    val scope = rememberCoroutineScope()
    val cafeId = cafe.optString("id")
    val organizationId = cafe.optString("organization_id")
    val formKey = "customer-profile:" + cafeId + ":"
    var name by rememberNativeDraftText(store, userId, formKey, "name", cafe.optString("name"))
    var phone by rememberNativeDraftText(store, userId, formKey, "phone", cafe.optString("phone"))
    var address by rememberNativeDraftText(store, userId, formKey, "address", cafe.optString("address"))
    var neighborhood by rememberNativeDraftText(store, userId, formKey, "neighborhood", cafe.optString("neighborhood"))
    var city by rememberNativeDraftText(store, userId, formKey, "city", cafe.optString("city", "تهران"))
    var needs by rememberNativeDraftText(store, userId, formKey, "needs_summary", cafe.optString("needs_summary"))
    var monthly by rememberNativeDraftText(store, userId, formKey, "monthly_consumption_kg", cafe.optString("monthly_consumption_kg"))
    var supplier by rememberNativeDraftText(store, userId, formKey, "current_supplier", cafe.optString("current_supplier"))
    var notes by rememberNativeDraftText(store, userId, formKey, "notes", cafe.optString("notes"))
    val initialCooperationStatus = requestedCooperationStatus?.takeIf {
        it in setOf("active", "negotiation", "temporarily_paused")
    } ?: when {
        cafe.optString("status").lowercase() in setOf("inactive", "archived") ||
            cafe.optString("cooperation_status").lowercase() == "temporarily_paused" -> "temporarily_paused"
        cafe.optString("cooperation_status").lowercase() == "active" -> "active"
        cafe.optString("status").lowercase() == "prospect" ||
            cafe.optString("cooperation_status").lowercase() in setOf("negotiation", "near_purchase", "unsuccessful") -> "negotiation"
        else -> "active"
    }
    var cooperationStatus by rememberNativeDraftText(store, userId, formKey, "cooperation_status", initialCooperationStatus)
    var preview by remember { mutableStateOf(false) }
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    val monthlyValue = parseNativeDecimal(monthly)
    val valid = name.isNotBlank() && (monthly.isBlank() || (monthlyValue != null && monthlyValue >= java.math.BigDecimal.ZERO))
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { NativeDialogTitle("ویرایش پرونده مشتری • " + cafe.optString("name"), onDismiss) },
        text = {
            Column(Modifier.height(520.dp).verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                OutlinedTextField(name, { name = it; preview = false }, label = { Text("نام کافه / مشتری") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                OutlinedTextField(phone, { phone = it; preview = false }, label = { Text("شماره تماس") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                OutlinedTextField(address, { address = it; preview = false }, label = { Text("نشانی") }, modifier = Modifier.fillMaxWidth(), minLines = 2)
                OutlinedTextField(neighborhood, { neighborhood = it; preview = false }, label = { Text("محله") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                OutlinedTextField(city, { city = it; preview = false }, label = { Text("شهر") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                OutlinedTextField(needs, { needs = it; preview = false }, label = { Text("نیاز و لاین مصرفی") }, modifier = Modifier.fillMaxWidth(), minLines = 2)
                OutlinedTextField(monthly, { monthly = it; preview = false }, label = { Text("مصرف ماهانه (کیلوگرم)") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                OutlinedTextField(supplier, { supplier = it; preview = false }, label = { Text("تأمین‌کننده فعلی") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                OutlinedTextField(notes, { notes = it; preview = false }, label = { Text("یادداشت پرونده") }, modifier = Modifier.fillMaxWidth(), minLines = 2)
                Text("وضعیت فعالیت مشتری", fontWeight = FontWeight.SemiBold)
                val selectedCooperationKey = when (cooperationStatus) {
                    "active" -> "active"
                    "temporarily_paused" -> "temporarily_paused"
                    else -> "negotiation"
                }
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(5.dp)) {
                    listOf(Triple("active", "فعال", Color(0xFF0B9B68)),
                        Triple("negotiation", "نیمه‌فعال", Color(0xFFD59A00)),
                        Triple("temporarily_paused", "غیرفعال", Color(0xFFC63848))).forEach { (key, label, tint) ->
                        if (selectedCooperationKey == key) {
                            Button(onClick = { cooperationStatus = key; preview = false },
                                colors = ButtonDefaults.buttonColors(containerColor = tint, contentColor = Color.White),
                                modifier = Modifier.weight(1f).nativePressFeedback()) {
                                Text(label, style = MaterialTheme.typography.labelSmall)
                            }
                        } else {
                            OutlinedButton(onClick = { cooperationStatus = key; preview = false }, modifier = Modifier.weight(1f).nativePressFeedback()) {
                                Text(label, color = tint, style = MaterialTheme.typography.labelSmall)
                            }
                        }
                    }
                }
                if (preview) {
                    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-4", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                        Column(Modifier.padding(10.dp)) {
                            Text("پیش‌نمایش تغییرات", fontWeight = FontWeight.Bold)
                            Text("مشتری: " + name)
                            Text("تماس: " + phone)
                            Text("محدوده: " + neighborhood + " • " + city)
                            Text("نشانی: " + address)
                            Text("نیاز: " + needs)
                            Text("مصرف ماهانه: " + monthly + " kg")
                            Text("تأمین‌کننده: " + supplier)
                            Text("یادداشت: " + notes)
                            Text("وضعیت فعالیت: " + when (cooperationStatus) {
                                "active" -> "فعال"
                                "temporarily_paused" -> "غیرفعال"
                                else -> "نیمه‌فعال"
                            })
                        }
                    }
                }
                if (!valid) Text("نام مشتری الزامی است و مصرف ماهانه باید عدد نامنفی باشد.", color = MaterialTheme.colorScheme.error, style = MaterialTheme.typography.bodySmall)
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error, style = MaterialTheme.typography.bodySmall)
            }
        },
        confirmButton = {
            Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                if (!preview) {
                    Button(onClick = { if (valid) { preview = true; error = "" } }, enabled = valid && !busy, modifier = Modifier.fillMaxWidth().nativePressFeedback()) { Text("پیش‌نمایش تغییرات") }
                } else {
                    Button(onClick = {
                        if (!valid) { error = "اطلاعات واردشده معتبر نیست."; preview = false; return@Button }
                        if (cafeId.isBlank() || organizationId.isBlank()) { error = "شناسه مشتری یا سازمان در رکورد موجود نیست؛ ذخیره متوقف شد."; return@Button }
                        busy = true
                        error = ""
                        scope.launch {
                            try {
                                val session = api.validSession()
                                val payload = JSONObject()
                                    .put("name", name.trim())
                                    .put("phone", phone.trim())
                                    .put("address", address.trim())
                                    .put("neighborhood", neighborhood.trim())
                                    .put("city", city.trim())
                                    .put("needs_summary", needs.trim())
                                    .put("monthly_consumption_kg", monthlyValue ?: JSONObject.NULL)
                                    .put("current_supplier", supplier.trim())
                                    .put("notes", notes.trim())
                                    .put("cooperation_status", cooperationStatus)
                                val filters = JSONObject().put("id", cafeId).put("organization_id", organizationId)
                                api.write("taj.crm", "cafes", "update", payload, filters)
                                val reread = api.read("taj.crm", "cafes", 2, filters)
                                val updated = (0 until reread.length()).mapNotNull { reread.optJSONObject(it) }
                                    .firstOrNull { it.optString("id") == cafeId }
                                    ?: throw IllegalStateException("بازخوانی مشتری پس از ذخیره انجام نشد.")
                                val savedMonthly = if (updated.isNull("monthly_consumption_kg")) null else updated.optString("monthly_consumption_kg").toBigDecimalOrNull()
                                if (updated.optString("organization_id") != organizationId || updated.optString("name") != name.trim() ||
                                    updated.optString("phone") != phone.trim() || updated.optString("address") != address.trim() ||
                                    updated.optString("neighborhood") != neighborhood.trim() || updated.optString("city") != city.trim() ||
                                    updated.optString("needs_summary") != needs.trim() || updated.optString("current_supplier") != supplier.trim() ||
                                    updated.optString("notes") != notes.trim() ||
                                    updated.optString("cooperation_status") != cooperationStatus ||
                                    (monthlyValue != null && (savedMonthly == null || savedMonthly.compareTo(monthlyValue) != 0)) ||
                                    (monthlyValue == null && monthly.isBlank() && savedMonthly != null)
                                ) throw IllegalStateException("تطبیق اطلاعات مشتری پس از ذخیره ناموفق بود.")
                                if (session.userId != userId) throw IllegalStateException("نشست کاربر با مالک فرم تطبیق ندارد.")
                                store.clearNativeDrafts(userId, formKey)
                                onSaved()
                            } catch (e: Exception) {
                                error = e.message ?: "ذخیره اطلاعات مشتری ناموفق بود."
                                preview = false
                            } finally { busy = false }
                        }
                    }, enabled = valid && !busy, modifier = Modifier.fillMaxWidth().nativePressFeedback()) { Text(if (busy) "در حال ذخیره و راستی‌آزمایی…" else "تأیید نهایی و ذخیره") }
                }
            }
        },
        dismissButton = { TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-49", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-29", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = onDismiss, enabled = !busy) { Text("بستن") } }
    )
}

@Composable
private fun CustomerProfileDialog(
    cafe: JSONObject,
    reports: List<JSONObject>,
    contacts: JSONArray,
    api: ApiClient,
    organizationId: String?,
    onRefresh: () -> Unit,
    canCreateInvoice: Boolean,
    canEditCustomerProfile: Boolean,
    onEditProfile: () -> Unit,
    onDismiss: () -> Unit,
    onNewVisit: () -> Unit,
    onNewInvoice: () -> Unit
) {
    var invoices by remember(cafe.optString("id")) { mutableStateOf<JSONArray?>(null) }
    var invoiceError by remember { mutableStateOf("") }
    val scope = rememberCoroutineScope()
    var customerReports by remember(cafe.optString("id")) {
        mutableStateOf(reports.filter { it.optString("cafe_id") == cafe.optString("id") })
    }
    var selectedLegacyReportIds by remember(cafe.optString("id")) { mutableStateOf(emptySet<String>()) }
    var linkedLegacyReportIds by remember(cafe.optString("id")) { mutableStateOf(emptySet<String>()) }
    var legacyLinkBusy by remember { mutableStateOf(false) }
    var legacyLinkError by remember { mutableStateOf("") }
    var legacyLinkSuccess by remember { mutableStateOf("") }
    fun legacyCafeNameKey(value: String): String =
        normalizeArea(value).replace(Regex("[\\p{Punct}،؛؟!…ـ]"), "").replace(Regex("\\s+"), "")
    val legacyReports = remember(cafe.optString("id"), reports, linkedLegacyReportIds) {
        reports.filter { report ->
            (report.isNull("cafe_id") || report.optString("cafe_id").isBlank()) &&
                report.optString("status") == "final" &&
                legacyCafeNameKey(report.optString("cafe_name_snapshot")) == legacyCafeNameKey(cafe.optString("name")) &&
                report.optString("id") !in linkedLegacyReportIds
        }
    }
    val customerContacts = (0 until contacts.length()).mapNotNull { contacts.optJSONObject(it) }
        .filter { it.optString("cafe_id") == cafe.optString("id") }
    LaunchedEffect(cafe.optString("id")) {
        try {
            val visitRows = api.readAll("taj.crm", "visit_reports", 500, JSONObject().put("cafe_id", cafe.optString("id")))
            customerReports = (0 until visitRows.length()).mapNotNull { visitRows.optJSONObject(it) }
        } catch (_: Exception) {
            customerReports = reports.filter { it.optString("cafe_id") == cafe.optString("id") }
        }
        try {
            invoices = api.readAll("taj.sales", "invoices", 500, JSONObject().put("cafe_id", cafe.optString("id")))
        } catch (e: Exception) {
            invoiceError = "تاریخچه فاکتور برای این نقش در دسترس نیست."
        }
    }
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { NativeDialogTitle(cafe.optString("name", "پرونده مشتری"), onDismiss) },
        text = {
            Column(Modifier.height(520.dp).verticalScroll(rememberScrollState())) {
                Text("تلفن: ${cafe.optString("phone")}")
                Text("محدوده: ${cafe.optString("area").ifBlank { cafe.optString("neighborhood", "ثبت نشده") }}")
                Text("نشانی: ${cafe.optString("address")}")
                Text("مصرف ماهانه: ${cafe.optString("monthly_consumption_kg")}")
                Text("تأمین‌کننده فعلی: ${cafe.optString("current_supplier")}")
                Text("نیاز / لاین مصرفی: ${cafe.optString("needs_summary")}")
                if (legacyReports.isNotEmpty()) {
                    Spacer(Modifier.height(8.dp))
                    Text("سوابق قدیمی بدون شناسه کافه", fontWeight = FontWeight.Bold)
                    Text("این گزارش‌ها فقط به‌دلیل نام دقیقاً مشابه پیشنهاد شده‌اند. پیش از اتصال، تاریخ، مدیر، تلفن و آدرس هر مورد را بررسی کن.", style = MaterialTheme.typography.bodySmall)
                    legacyReports.forEach { report ->
                        val reportId = report.optString("id")
                        Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-5", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                            Row(Modifier.fillMaxWidth().padding(8.dp), verticalAlignment = Alignment.Top) {
                                Checkbox(
                                    checked = reportId in selectedLegacyReportIds,
                                    onCheckedChange = { checked ->
                                        selectedLegacyReportIds = if (checked) selectedLegacyReportIds + reportId else selectedLegacyReportIds - reportId
                                    }
                                )
                                Column(Modifier.weight(1f)) {
                                    Text("تاریخ: " + report.optString("visit_date").take(10))
                                    Text("نام ثبت‌شده: " + report.optString("cafe_name_snapshot"))
                                    Text("مدیر: " + report.optString("manager_name_snapshot").ifBlank { "ثبت نشده" })
                                    Text("تلفن: " + report.optString("phone_snapshot").ifBlank { "ثبت نشده" })
                                    Text("آدرس: " + report.optString("address_snapshot").ifBlank { "ثبت نشده" })
                                    if (report.optString("report_text").isNotBlank()) Text(report.optString("report_text"), style = MaterialTheme.typography.bodySmall)
                                }
                            }
                        }
                    }
                    Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-50", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), 
                        enabled = canEditCustomerProfile && !legacyLinkBusy && selectedLegacyReportIds.isNotEmpty() && !organizationId.isNullOrBlank(),
                        onClick = {
                            val orgId = organizationId
                            if (orgId.isNullOrBlank()) { legacyLinkError = "سازمان فعال پیدا نشد."; return@Button }
                            val ids = selectedLegacyReportIds.toList()
                            legacyLinkBusy = true
                            legacyLinkError = ""
                            legacyLinkSuccess = ""
                            scope.launch {
                                try {
                                    val idArray = JSONArray().apply { ids.forEach { put(it) } }
                                    val response = api.rpc(
                                        "taj_crm_link_unassigned_visit_history",
                                        JSONObject().put("p_organization_id", orgId).put("p_cafe_id", cafe.optString("id"))
                                            .put("p_report_ids", idArray).put("p_confirm", true)
                                    )
                                    val result = response.optJSONObject("data") ?: response
                                    if (!result.optBoolean("saved", false) || result.optInt("linked_count") != ids.size) {
                                        throw IllegalStateException("تعداد سوابق متصل‌شده با موارد انتخابی مطابقت ندارد.")
                                    }
                                    val verified = api.readAll("taj.crm", "visit_reports", 500, JSONObject().put("cafe_id", cafe.optString("id")))
                                    val verifiedRows = (0 until verified.length()).mapNotNull { verified.optJSONObject(it) }
                                    val verifiedIds = verifiedRows.map { it.optString("id") }.toSet()
                                    if (!ids.all { it in verifiedIds }) throw IllegalStateException("بازخوانی مستقل اتصال سوابق تأیید نشد؛ دوباره اجرا نکن.")
                                    customerReports = verifiedRows
                                    linkedLegacyReportIds = linkedLegacyReportIds + ids
                                    selectedLegacyReportIds = emptySet()
                                    legacyLinkSuccess = ids.size.toString() + " گزارش قدیمی به شناسه همین کافه متصل شد."
                                    onRefresh()
                                } catch (e: Exception) {
                                    legacyLinkError = e.message ?: "اتصال سوابق قدیمی ناموفق بود."
                                } finally {
                                    legacyLinkBusy = false
                                }
                            }
                        }
                    ) { Text(if (legacyLinkBusy) "در حال اتصال…" else "اتصال سوابق انتخاب‌شده به شناسه این کافه") }
                    if (!canEditCustomerProfile) Text("اتصال سوابق قدیمی فقط با دسترسی مدیر سازمان امکان‌پذیر است.", style = MaterialTheme.typography.bodySmall)
                    if (legacyLinkError.isNotBlank()) Text(legacyLinkError, color = MaterialTheme.colorScheme.error)
                    if (legacyLinkSuccess.isNotBlank()) Text(legacyLinkSuccess, color = MaterialTheme.colorScheme.primary)
                }
                Spacer(Modifier.height(8.dp))
                Text("مخاطبان و تصمیم‌گیرندگان", fontWeight = FontWeight.Bold)
                if (customerContacts.isEmpty()) Text("مخاطبی ثبت نشده است.", style = MaterialTheme.typography.bodySmall)
                customerContacts.forEach { contact ->
                    Text("${contact.optString("full_name")} • ${contact.optString("phone")} • ${contact.optString("role_title")}")
                }
                Text("سوابق ویزیت", fontWeight = FontWeight.Bold)
                customerReports.forEach { report ->
                    Card(Modifier.fillMaxWidth().padding(vertical = 3.dp)) {
                        Column(Modifier.padding(8.dp)) {
                            Text(formatJalaliDate(report.optString("visit_date")), style = MaterialTheme.typography.labelSmall)
                            Text(report.optString("report_text"))
                        }
                    }
                }
                Text("فاکتورها و سفارش‌ها", fontWeight = FontWeight.Bold, modifier = Modifier.padding(top = 8.dp))
                if (invoiceError.isNotBlank()) Text(invoiceError, style = MaterialTheme.typography.bodySmall)
                if (invoices != null) {
                    val rows = invoices!!
                    if (rows.length() == 0) Text("فاکتوری ثبت نشده است.", style = MaterialTheme.typography.bodySmall)
                    for (index in 0 until rows.length()) {
                        val invoice = rows.optJSONObject(index) ?: continue
                        Text("شماره ${invoice.optString("invoice_number")} • ${invoice.optString("total")} ${invoice.optString("currency")} • ${formatJalaliDate(invoice.optString("issue_date"))}")
                    }
                } else if (invoiceError.isBlank()) {
                    Text("در حال دریافت تاریخچه فاکتور…", style = MaterialTheme.typography.bodySmall)
                }
            }
        },
        confirmButton = {
            Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                if (canEditCustomerProfile) OutlinedButton(onClick = onEditProfile, modifier = Modifier.fillMaxWidth()) { Text("ویرایش اطلاعات مشتری") }
                Button(onClick = onNewVisit, modifier = Modifier.fillMaxWidth()) { Text("ثبت گزارش ویزیت جدید") }
                if (canCreateInvoice) OutlinedButton(onClick = onNewInvoice, modifier = Modifier.fillMaxWidth()) { Text("صدور فاکتور برای همین مشتری") }
            }
        },
        dismissButton = { TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-54", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-30", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = onDismiss) { Text("بستن") } }
    )
}

@Composable
private fun ProductsNativeScreen(
    products: JSONArray,
    prices: JSONArray,
    organizationId: String?,
    canManage: Boolean,
    userId: String,
    store: SecureSessionStore,
    api: ApiClient,
    workflow: JSONObject?,
    visualPhotoRefresh: Int,
    visualPhotoMessage: String,
    layoutEditMode: Boolean,
    layoutRevision: Int,
    onPickImage: (String, String) -> Unit,
    onOpenRelated: (String) -> Unit,
    onRefresh: () -> Unit
) {
    val context = LocalContext.current
    var createProduct by remember(userId) { mutableStateOf(false) }
    var priceProduct by remember(userId) { mutableStateOf<JSONObject?>(null) }
    var deactivateProduct by remember { mutableStateOf<JSONObject?>(null) }
    var editProduct by remember(userId) { mutableStateOf<JSONObject?>(null) }
    var historyProduct by remember(userId) { mutableStateOf<JSONObject?>(null) }
    var productSearch by remember(userId) { mutableStateOf("") }
    val scope = rememberCoroutineScope()
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    Column(Modifier.fillMaxSize()) {
        NativeSpecializedWorkflowNavigator("taj.products", workflow, store, userId, onOpenRelated)
        Text("کاتالوگ و قیمت‌های TAJ", style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Bold)
        Text("محصولات: ${products.length()} • نسخه‌های قیمت: ${prices.length()}", style = MaterialTheme.typography.bodySmall)
        if (visualPhotoMessage.isNotBlank()) Text(visualPhotoMessage, style = MaterialTheme.typography.labelSmall)
        OutlinedTextField(productSearch, { productSearch = it }, label = { Text("جست‌وجوی نام، کد، دسته یا خاستگاه محصول") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
        if (canManage) Button(onClick = { createProduct = true; store.setLastNativeDialog(userId, "taj.products", "new_product") }, modifier = Modifier.fillMaxWidth()) { Text("افزودن محصول جدید") }
        if (canManage && store.hasNativeDraft(userId, "product:new:")) {
            TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-56", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-31", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { createProduct = true; store.setLastNativeDialog(userId, "taj.products", "new_product") }) {
                Text("پیش‌نویس محصول • " + (store.nativeDraft(userId, "product:new:name")?.ifBlank { "محصول جدید" } ?: "محصول جدید"))
            }
        }
        if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
        val normalizedProductQuery = productSearch.trim().lowercase()
        val visibleProducts = (0 until products.length()).mapNotNull { products.optJSONObject(it) }.filter { product ->
            val searchable = listOf(product.optString("name"), product.optString("sku"), product.optString("category"), product.optString("group_code"), product.optString("origin_name"), product.optString("origin_country")).joinToString(" ").lowercase()
            normalizedProductQuery.isBlank() || searchable.contains(normalizedProductQuery)
        }
        LazyColumn(verticalArrangement = Arrangement.spacedBy(8.dp)) {
            if (visibleProducts.isEmpty()) item { Text(if (products.length() == 0) "هنوز محصولی ثبت نشده است." else "محصولی با این جست‌وجو پیدا نشد.", style = MaterialTheme.typography.bodySmall) }
            items(visibleProducts) { product ->
                val id = product.optString("id")
                val productPrices = (0 until prices.length()).mapNotNull { prices.optJSONObject(it) }.filter { it.optString("product_id") == id }
                Card(Modifier.then(nativeLayoutModifier(context, "product-$id", layoutRevision, layoutEditMode)).fillMaxWidth()) {
                    Box(Modifier.fillMaxWidth()) {
                    NativeDeviceBackgroundImage(userId, "product", id, visualPhotoRefresh, alpha = 0.22f, modifier = Modifier.matchParentSize())
                    Column(Modifier.padding(14.dp)) {
                        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                            NativeDeviceProfileImage(userId, "product", id, visualPhotoRefresh)
                            Column(Modifier.weight(1f)) {
                                Text(product.optString("name", "محصول بدون نام"), fontWeight = FontWeight.SemiBold)
                                Text(product.optString("sku", "بدون کد") + " • " + product.optString("category", "بدون دسته‌بندی"), style = MaterialTheme.typography.bodySmall)
                                Text(if (product.optBoolean("is_active", true)) "فعال" else "غیرفعال", style = MaterialTheme.typography.labelSmall)
                            }
                            NativeBlackSilverAction("＋ تصویر", onClick = { onPickImage("product", id) }, modifier = Modifier, layoutKey = "action-product-$id")
                        }
                        if (productPrices.isNotEmpty()) {
                            val current = productPrices.firstOrNull { it.optBoolean("is_current", false) }
                            Text("قیمت جاری: " + (current?.optString("price") ?: "ثبت نشده") + " " + (current?.optString("currency") ?: ""))
                            OutlinedButton(onClick = { historyProduct = product }, modifier = Modifier.fillMaxWidth()) { Text("مشاهده تاریخچه قیمت (" + productPrices.size + ")") }
                        } else Text("قیمت ثبت‌شده‌ای برای این محصول پیدا نشد.", style = MaterialTheme.typography.bodySmall)
                        if (canManage) {
                            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-58", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                                    priceProduct = product
                                    store.setLastNativeDialog(userId, "taj.products", "price")
                                    store.setLastNativeDialogPayload(userId, "taj.products", id)
                                }, enabled = product.optBoolean("is_active", true)) { Text("ثبت قیمت جدید") }
                                OutlinedButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-59", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                                    editProduct = product
                                    store.setLastNativeDialog(userId, "taj.products", "edit_product")
                                    store.setLastNativeDialogPayload(userId, "taj.products", id)
                                }) { Text("ویرایش نام") }
                                OutlinedButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-60", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { deactivateProduct = product }, enabled = product.optBoolean("is_active", true)) { Text("غیرفعال‌سازی") }
                            }
                            if (canManage && store.hasNativeDraft(userId, "price:$id:")) {
                                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-61", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-32", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                                    priceProduct = product
                                    store.setLastNativeDialog(userId, "taj.products", "price")
                                    store.setLastNativeDialogPayload(userId, "taj.products", id)
                                }) { Text("ادامه پیش‌نویس قیمت") }
                            }
                            if (canManage && store.hasNativeDraft(userId, "product:$id:")) {
                                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-62", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-33", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                                    editProduct = product
                                    store.setLastNativeDialog(userId, "taj.products", "edit_product")
                                    store.setLastNativeDialogPayload(userId, "taj.products", id)
                                }) { Text("ادامه پیش‌نویس ویرایش محصول") }
                            }
                        } else Text("دسترسی این حساب به کاتالوگ فقط خواندنی است.", style = MaterialTheme.typography.labelSmall)
                    }
                    }
                }
            }
        }
    }
    priceProduct?.let { product ->
        ProductPriceDialog(product, organizationId, store, userId, api,
            onDismiss = {
                priceProduct = null
                store.setLastNativeDialog(userId, "taj.products", null)
                store.setLastNativeDialogPayload(userId, "taj.products", null)
            },
            onSaved = {
                priceProduct = null
                store.setLastNativeDialog(userId, "taj.products", null)
                store.setLastNativeDialogPayload(userId, "taj.products", null)
                onRefresh()
            })
    }
    editProduct?.let { product ->
        ProductEditorDialog(product, organizationId, store, userId, api,
            onDismiss = {
                editProduct = null
                store.setLastNativeDialog(userId, "taj.products", null)
                store.setLastNativeDialogPayload(userId, "taj.products", null)
            },
            onSaved = {
                editProduct = null
                store.setLastNativeDialog(userId, "taj.products", null)
                store.setLastNativeDialogPayload(userId, "taj.products", null)
                onRefresh()
            })
    }
    if (createProduct) {
        ProductEditorDialog(null, organizationId, store, userId, api,
            onDismiss = { createProduct = false; store.setLastNativeDialog(userId, "taj.products", null) },
            onSaved = { createProduct = false; store.setLastNativeDialog(userId, "taj.products", null); store.clearNativeDrafts(userId, "product:new:"); onRefresh() })
    }
    historyProduct?.let { product ->
        val historyRows = (0 until prices.length()).mapNotNull { prices.optJSONObject(it) }
            .filter { it.optString("product_id") == product.optString("id") }
            .sortedByDescending { it.optString("effective_from") }
        AlertDialog(
            onDismissRequest = { historyProduct = null },
            title = { NativeDialogTitle("تاریخچه قیمت • " + product.optString("name")) { historyProduct = null } },
            text = {
                Column(Modifier.height(420.dp).verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    if (historyRows.isEmpty()) Text("نسخه قیمتی ثبت نشده است.")
                    historyRows.forEach { version ->
                        Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-6", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                            Column(Modifier.padding(10.dp)) {
                                Text(version.optString("price_label").ifBlank { "قیمت بدون عنوان" }, fontWeight = FontWeight.SemiBold)
                                Text(version.optString("price") + " " + version.optString("currency") + " / kg")
                                val rawDate = version.optString("effective_from").take(10)
                                val jalaliDate = runCatching { JalaliCalendar.fromGregorian(LocalDate.parse(rawDate)) }.getOrDefault(rawDate)
                                Text("شروع اعتبار: " + jalaliDate)
                                Text(if (version.optBoolean("is_current", false)) "نسخه جاری" else "نسخه تاریخی", style = MaterialTheme.typography.labelSmall)
                                if (version.optString("notes").isNotBlank()) Text(version.optString("notes"), style = MaterialTheme.typography.bodySmall)
                            }
                        }
                    }
                }
            },
            confirmButton = { TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-63", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-34", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { historyProduct = null }) { Text("بستن") } }
        )
    }
    deactivateProduct?.let { product ->
        AlertDialog(
            onDismissRequest = { deactivateProduct = null },
            title = { NativeDialogTitle("غیرفعال‌سازی محصول") { deactivateProduct = null } },
            text = { Text("محصول «${product.optString("name")}» از کاتالوگ فعال خارج می‌شود. سابقه و نسخه‌های قیمت حذف نمی‌شوند.") },
            confirmButton = {
                Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-64", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), enabled = !busy, onClick = {
                    busy = true
                    error = ""
                    scope.launch {
                        try {
                            api.write("taj.products", "products", "update", JSONObject().put("is_active", false), JSONObject().put("id", product.optString("id")))
                            val verified = api.read("taj.products", "products", 1, JSONObject().put("id", product.optString("id")))
                            if (verified.optJSONObject(0)?.optBoolean("is_active", true) != false) throw IllegalStateException("بازخوانی مستقل غیرفعال‌سازی تأیید نشد.")
                            deactivateProduct = null
                            onRefresh()
                        } catch (e: Exception) { error = e.message ?: "غیرفعال‌سازی ناموفق بود." }
                        finally { busy = false }
                    }
                }) { Text(if (busy) "در حال انجام…" else "تأیید غیرفعال‌سازی") }
            },
            dismissButton = { TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-65", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-35", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { deactivateProduct = null }) { Text("انصراف") } }
        )
    }
}

@Composable
private fun ProductPriceDialog(
    product: JSONObject,
    organizationId: String?,
    store: SecureSessionStore,
    userId: String,
    api: ApiClient,
    onDismiss: () -> Unit,
    onSaved: () -> Unit,
    onPrepared: ((JSONObject) -> Unit)? = null,
    sharedTerritory: JSONObject? = null,
    sharedTerritoryId: String? = null
) {
    val scope = rememberCoroutineScope()
    val formKey = "price:" + product.optString("id")
    var label by rememberNativeDraftText(store, userId, formKey, "label", "فروش عادی")
    var currency by rememberNativeDraftText(store, userId, formKey, "currency", "TOMAN")
    var price by rememberNativeDraftText(store, userId, formKey, "price", "")
    var effectiveDate by rememberNativeDraftText(store, userId, formKey, "effective_date", JalaliCalendar.fromGregorian(LocalDate.now(ZoneId.of("Asia/Tehran"))))
    var notes by rememberNativeDraftText(store, userId, formKey, "notes", "")
    var preview by remember { mutableStateOf(false) }
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { NativeDialogTitle("نسخه قیمت جدید • ${product.optString("name")}", onDismiss) },
        text = {
            Column(Modifier.height(460.dp).verticalScroll(rememberScrollState())) {
                OutlinedTextField(label, { label = it; preview = false }, label = { Text("عنوان قیمت") }, modifier = Modifier.fillMaxWidth())
                Text("واحد قیمت: کیلوگرم (kg)", style = MaterialTheme.typography.bodyMedium)
                OutlinedTextField(currency, { currency = it; preview = false }, label = { Text("ارز (TOMAN / IRR)") }, modifier = Modifier.fillMaxWidth())
                OutlinedTextField(price, { price = it; preview = false }, label = { Text("مبلغ") }, modifier = Modifier.fillMaxWidth())
                OutlinedTextField(effectiveDate, { effectiveDate = it; preview = false }, label = { Text("تاریخ شروع — شمسی") }, modifier = Modifier.fillMaxWidth())
                OutlinedTextField(notes, { notes = it; preview = false }, label = { Text("توضیحات") }, modifier = Modifier.fillMaxWidth(), minLines = 2)
                if (preview) {
                    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-7", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                        Column(Modifier.padding(10.dp)) {
                            Text("پیش‌نمایش ثبت", fontWeight = FontWeight.Bold)
                            Text("محصول: ${product.optString("name")}")
                            Text("عنوان: $label • واحد: kg • ارز: $currency")
                            Text("مبلغ: $price • شروع: $effectiveDate")
                        }
                    }
                }
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        },
        confirmButton = {
            if (!preview) {
                Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-66", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { preview = true }, enabled = label.isNotBlank() && price.isNotBlank() && effectiveDate.isNotBlank()) { Text("پیش‌نمایش") }
            } else {
                Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-67", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), enabled = !busy, onClick = {
                    val orgId = organizationId
                    if (orgId.isNullOrBlank()) { error = "سازمان فعال پیدا نشد."; return@Button }
                    busy = true
                    scope.launch {
                        try {
                            val amount = price.replace("٬","").replace(",","").replace(" ","")
                                .replace('۰','0').replace('۱','1').replace('۲','2').replace('۳','3').replace('۴','4')
                                .replace('۵','5').replace('۶','6').replace('۷','7').replace('۸','8').replace('۹','9').toBigDecimal()
                            require(amount > java.math.BigDecimal.ZERO) { "قیمت باید بیشتر از صفر باشد." }
                            val normalizedCurrency = currency.trim().uppercase()
                            require(normalizedCurrency in setOf("TOMAN", "IRR")) { "ارز باید تومان (TOMAN) یا ریال (IRR) باشد." }
                            val isoDate = JalaliCalendar.toGregorian(effectiveDate).toString()
                            val result = api.rpc("alfa_dragon_commit_product_price_version",
                                JSONObject().put("p_organization_id", orgId).put("p_product_id", product.optString("id"))
                                    .put("p_price_label", label.trim()).put("p_unit", "kg").put("p_currency", normalizedCurrency)
                                    .put("p_price", amount).put("p_effective_from", isoDate).put("p_notes", notes.trim())
                                    .put("p_confirm_final_write", true))
                            val priceId = result.optString("data")
                            if (priceId.isBlank()) throw IllegalStateException("شناسه نسخه قیمت از سرور برنگشت.")
                            val verified = api.read("taj.products", "product_price_versions", 1, JSONObject().put("id", priceId))
                            val savedPrice = verified.optJSONObject(0)
                                ?: throw IllegalStateException("بازخوانی مستقل نسخه قیمت تأیید نشد؛ دوباره ثبت نکن.")
                            val savedAmount = savedPrice.optString("price").toBigDecimalOrNull()
                            if (savedPrice.optString("product_id") != product.optString("id") ||
                                savedPrice.optString("unit") != "kg" ||
                                savedPrice.optString("currency") != normalizedCurrency ||
                                savedPrice.optString("effective_from").take(10) != isoDate ||
                                savedAmount == null || savedAmount.compareTo(amount) != 0 ||
                                !savedPrice.optBoolean("is_current", false)
                            ) throw IllegalStateException("مبلغ، واحد، ارز، تاریخ یا وضعیت جاری نسخه قیمت پس از ذخیره با پیش‌نمایش مطابقت ندارد؛ دوباره ثبت نکن.")
                            store.clearNativeDrafts(userId, formKey)
                            onSaved()
                        } catch (e: Exception) {
                            error = e.message ?: "ثبت نسخه قیمت ناموفق بود."
                            preview = false
                        } finally { busy = false }
                    }
                }) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی و ثبت") }
            }
        },
        dismissButton = { TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-68", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-36", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = onDismiss) { Text("بستن") } }
    )
}

@Composable
private fun ProductEditorDialog(
    existingProduct: JSONObject?,
    organizationId: String?,
    store: SecureSessionStore,
    userId: String,
    api: ApiClient,
    onDismiss: () -> Unit,
    onSaved: () -> Unit,
    onPrepared: ((JSONObject) -> Unit)? = null
) {
    val scope = rememberCoroutineScope()
    val formKey = "product:" + (existingProduct?.optString("id")?.takeIf { it.isNotBlank() } ?: "new")
    var name by rememberNativeDraftText(store, userId, formKey, "name", existingProduct?.optString("name").orEmpty())
    var groupCode by rememberNativeDraftText(store, userId, formKey, "group_code", existingProduct?.optString("group_code")?.ifBlank { "coffee" } ?: "coffee")
    var productType by rememberNativeDraftText(store, userId, formKey, "product_type", existingProduct?.optString("product_type")?.ifBlank { "blend" } ?: "blend")
    var sku by rememberNativeDraftText(store, userId, formKey, "sku", existingProduct?.optString("sku").orEmpty())
    var species by rememberNativeDraftText(store, userId, formKey, "species", existingProduct?.optString("species").orEmpty())
    var originName by rememberNativeDraftText(store, userId, formKey, "origin_name", existingProduct?.optString("origin_name").orEmpty())
    var originCountry by rememberNativeDraftText(store, userId, formKey, "origin_country", existingProduct?.optString("origin_country").orEmpty())
    var arabica by rememberNativeDraftText(store, userId, formKey, "arabica_percent", existingProduct?.optString("arabica_percent").orEmpty().ifBlank { if (existingProduct == null) "50" else "" })
    var robusta by rememberNativeDraftText(store, userId, formKey, "robusta_percent", existingProduct?.optString("robusta_percent").orEmpty().ifBlank { if (existingProduct == null) "50" else "" })
    var grade by rememberNativeDraftText(store, userId, formKey, "grade", existingProduct?.optString("grade").orEmpty())
    var description by rememberNativeDraftText(store, userId, formKey, "description", existingProduct?.optString("description").orEmpty())
    var isActive by rememberNativeDraftBoolean(store, userId, formKey, "is_active", existingProduct?.optBoolean("is_active", true) ?: true)
    var groupMenu by remember { mutableStateOf(false) }
    var typeMenu by remember { mutableStateOf(false) }
    var speciesMenu by remember { mutableStateOf(false) }
    var gradeMenu by remember { mutableStateOf(false) }
    var preview by remember { mutableStateOf(false) }
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    fun invalidate() { preview = false }
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { NativeDialogTitle(if (existingProduct == null) "ثبت محصول جدید" else "ویرایش مشخصات محصول", onDismiss) },
        text = {
            Column(Modifier.height(520.dp).verticalScroll(rememberScrollState())) {
                OutlinedTextField(name, { name = it; invalidate() }, label = { Text("نام محصول") }, modifier = Modifier.fillMaxWidth())
                Text("گروه محصول", fontWeight = FontWeight.SemiBold)
                Box {
                    OutlinedButton(onClick = { groupMenu = true }, modifier = Modifier.fillMaxWidth()) { Text(when(groupCode) { "coffee" -> "قهوه"; "powder" -> "پودر"; else -> "چای" }) }
                    DropdownMenu(expanded = groupMenu, onDismissRequest = { groupMenu = false }) {
                        listOf("coffee" to "قهوه", "powder" to "پودر", "tea" to "چای").forEach { (value,label) ->
                            DropdownMenuItem(text = { Text(label) }, onClick = {
                                groupCode = value
                                when (value) {
                                    "coffee" -> {
                                        productType = if (productType in setOf("single_origin", "blend")) productType else "blend"
                                        if (productType == "blend" && arabica.isBlank() && robusta.isBlank()) { arabica = "50"; robusta = "50" }
                                    }
                                    "powder" -> { productType = "powder"; species = ""; arabica = ""; robusta = "" }
                                    else -> { productType = "tea"; species = ""; arabica = ""; robusta = "" }
                                }
                                invalidate()
                                groupMenu = false
                            })
                        }
                    }
                }
                Text("نوع محصول", fontWeight = FontWeight.SemiBold)
                Box {
                    OutlinedButton(onClick = { typeMenu = true }, modifier = Modifier.fillMaxWidth()) { Text(when(productType) { "single_origin" -> "تک‌خاستگاه"; "blend" -> "ترکیبی"; "powder" -> "پودر"; else -> "چای" }) }
                    DropdownMenu(expanded = typeMenu, onDismissRequest = { typeMenu = false }) {
                        val allowedTypes = when (groupCode) {
                            "coffee" -> listOf("single_origin" to "تک‌خاستگاه", "blend" to "ترکیبی")
                            "powder" -> listOf("powder" to "پودر")
                            else -> listOf("tea" to "چای")
                        }
                        allowedTypes.forEach { (value,label) ->
                            DropdownMenuItem(text = { Text(label) }, onClick = {
                                productType = value
                                if (value == "single_origin") {
                                    if (species == "arabica") { arabica = "100"; robusta = "0" }
                                    else if (species == "robusta") { arabica = "0"; robusta = "100" }
                                    else { arabica = ""; robusta = "" }
                                } else if (value == "blend") {
                                    if (arabica.isBlank() && robusta.isBlank()) { arabica = "50"; robusta = "50" }
                                } else { species = ""; arabica = ""; robusta = "" }
                                invalidate()
                                typeMenu = false
                            })
                        }
                    }
                }
                OutlinedTextField(sku, { sku = it; invalidate() }, label = { Text("کد محصول") }, modifier = Modifier.fillMaxWidth())
                if (groupCode == "coffee" && productType == "single_origin") {
                    Text("گونه", fontWeight = FontWeight.SemiBold)
                    Box {
                        OutlinedButton(onClick = { speciesMenu = true }, modifier = Modifier.fillMaxWidth()) { Text(when(species) { "arabica" -> "عربیکا"; "robusta" -> "روبوستا"; else -> "ثبت نشده" }) }
                        DropdownMenu(expanded = speciesMenu, onDismissRequest = { speciesMenu = false }) {
                            listOf("" to "ثبت نشده", "arabica" to "عربیکا", "robusta" to "روبوستا").forEach { (value,label) ->
                                DropdownMenuItem(text = { Text(label) }, onClick = {
                                    species = value
                                    if (value == "arabica") { arabica = "100"; robusta = "0" }
                                    else if (value == "robusta") { arabica = "0"; robusta = "100" }
                                    else { arabica = ""; robusta = "" }
                                    invalidate()
                                    speciesMenu = false
                                })
                            }
                        }
                    }
                }
                OutlinedTextField(originName, { originName = it; invalidate() }, label = { Text("خاستگاه") }, modifier = Modifier.fillMaxWidth())
                OutlinedTextField(originCountry, { originCountry = it; invalidate() }, label = { Text("کشور مبدأ") }, modifier = Modifier.fillMaxWidth())
                if (groupCode == "coffee" && productType == "blend") {
                    val arabicaRatio = arabica.toFloatOrNull()?.coerceIn(0f, 100f) ?: 50f
                    Text("سازنده ترکیب قهوه", fontWeight = FontWeight.SemiBold)
                    Slider(
                        value = arabicaRatio,
                        onValueChange = { value ->
                            val percent = value.toInt().coerceIn(0, 100)
                            arabica = percent.toString()
                            robusta = (100 - percent).toString()
                            invalidate()
                        },
                        valueRange = 0f..100f,
                        steps = 99
                    )
                    Text("عربیکا: " + arabica + "٪ • روبوستا: " + robusta + "٪")
                    OutlinedTextField(arabica, { arabica = it; robusta = (100 - (it.toIntOrNull() ?: 0)).toString(); invalidate() }, label = { Text("درصد عربیکا") }, modifier = Modifier.fillMaxWidth())
                    OutlinedTextField(robusta, { robusta = it; arabica = (100 - (it.toIntOrNull() ?: 0)).toString(); invalidate() }, label = { Text("درصد روبوستا") }, modifier = Modifier.fillMaxWidth())
                }
                if (groupCode == "coffee" && productType == "single_origin") {
                    Text("ترکیب خالص: عربیکا " + arabica + "٪ • روبوستا " + robusta + "٪", style = MaterialTheme.typography.bodySmall)
                }
                Text("درجه", fontWeight = FontWeight.SemiBold)
                Box {
                    OutlinedButton(onClick = { gradeMenu = true }, modifier = Modifier.fillMaxWidth()) { Text(grade.ifBlank { "ثبت نشده" }) }
                    DropdownMenu(expanded = gradeMenu, onDismissRequest = { gradeMenu = false }) {
                        listOf("" to "ثبت نشده", "A" to "A", "B" to "B", "AB" to "AB").forEach { (value,label) ->
                            DropdownMenuItem(text = { Text(label) }, onClick = { grade = value; invalidate(); gradeMenu = false })
                        }
                    }
                }
                Text("واحد: کیلوگرم", style = MaterialTheme.typography.bodySmall)
                OutlinedTextField(description, { description = it; invalidate() }, label = { Text("توضیحات") }, modifier = Modifier.fillMaxWidth(), minLines = 2)
                Row(verticalAlignment = Alignment.CenterVertically) {
                    androidx.compose.material3.Checkbox(checked = isActive, onCheckedChange = { isActive = it; invalidate() })
                    Text("محصول فعال باشد")
                }
                if (preview) {
                    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-8", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                        Column(Modifier.padding(10.dp)) {
                            Text("پیش‌نمایش مشخصات", fontWeight = FontWeight.Bold)
                            Text(name)
                            Text("$groupCode • $productType • $sku")
                            if (groupCode == "coffee") Text("عربیکا: ${arabica.ifBlank { "—" }}٪ • روبوستا: ${robusta.ifBlank { "—" }}٪")
                            Text("وضعیت: ${if (isActive) "فعال" else "غیرفعال"}")
                        }
                    }
                }
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        },
        confirmButton = {
            if (!preview) {
                Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-73", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    try {
                        require(name.isNotBlank()) { "نام محصول الزامی است." }
                        require(
                            (groupCode == "coffee" && productType in setOf("single_origin","blend")) ||
                            (groupCode == "powder" && productType == "powder") ||
                            (groupCode == "tea" && productType == "tea")
                        ) { "گروه محصول و نوع آن با یکدیگر سازگار نیستند." }
                        val a = if (groupCode == "coffee") arabica.takeIf { it.isNotBlank() }?.toInt() else null
                        val r = if (groupCode == "coffee") robusta.takeIf { it.isNotBlank() }?.toInt() else null
                        require(a == null || a in 0..100) { "درصد عربیکا باید بین صفر تا صد باشد." }
                        require(r == null || r in 0..100) { "درصد روبوستا باید بین صفر تا صد باشد." }
                        if (groupCode == "coffee" && productType == "blend") require(a != null && r != null && a + r == 100) { "در محصول ترکیبی، مجموع عربیکا و روبوستا باید دقیقاً ۱۰۰ باشد." }
                        if (groupCode == "coffee" && productType == "single_origin") {
                            require(species in setOf("arabica","robusta")) { "برای محصول تک‌خاستگاه، گونه عربیکا یا روبوستا را انتخاب کن." }
                            if (species == "arabica") require(a == 100 && r == 0) { "برای عربیکای خالص باید ۱۰۰٪ عربیکا ثبت شود." }
                            if (species == "robusta") require(r == 100 && a == 0) { "برای روبوستای خالص باید ۱۰۰٪ روبوستا ثبت شود." }
                        }
                        preview = true
                        error = ""
                    } catch (e: Exception) { error = e.message ?: "مشخصات محصول معتبر نیست." }
                }, enabled = name.isNotBlank()) { Text("پیش‌نمایش") }
            } else {
                Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-74", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), enabled = !busy, onClick = {
                    val orgId = organizationId
                    if (orgId.isNullOrBlank()) { error = "سازمان فعال پیدا نشد."; return@Button }
                    busy = true
                    scope.launch {
                        try {
                            fun optionalText(value: String): Any = value.trim().takeIf { it.isNotBlank() } ?: JSONObject.NULL
                            fun optionalNumber(value: String): Any = value.trim().takeIf { it.isNotBlank() }?.toInt() ?: JSONObject.NULL
                            val record = JSONObject()
                                .put("organization_id", orgId)
                                .put("name", name.trim())
                                .put("group_code", groupCode)
                                .put("product_type", productType)
                                .put("sku", optionalText(sku))
                                .put("species", if (groupCode == "coffee" && productType == "single_origin") optionalText(species) else JSONObject.NULL)
                                .put("origin_name", optionalText(originName))
                                .put("origin_country", optionalText(originCountry))
                                .put("arabica_percent", if (groupCode == "coffee") optionalNumber(arabica) else JSONObject.NULL)
                                .put("robusta_percent", if (groupCode == "coffee") optionalNumber(robusta) else JSONObject.NULL)
                                .put("grade", optionalText(grade))
                                .put("default_unit", "kg")
                                .put("description", optionalText(description))
                                .put("is_active", isActive)
                            val result = if (existingProduct == null) {
                                api.write("taj.products", "products", "insert", record)
                            } else {
                                api.write("taj.products", "products", "update", record, JSONObject().put("id", existingProduct.optString("id")))
                            }
                            val id = if (existingProduct != null) existingProduct.optString("id") else result.optJSONObject("data")?.optString("id").orEmpty()
                            if (id.isBlank()) throw IllegalStateException("شناسه محصول از سرور برنگشت.")
                            val verified = api.read("taj.products", "products", 1, JSONObject().put("id", id))
                            val saved = verified.optJSONObject(0)
                                ?: throw IllegalStateException("محصول ذخیره شد اما بازخوانی مستقل آن ممکن نبود؛ دوباره ثبت نکن.")
                            val savedArabica = if (saved.isNull("arabica_percent")) null else saved.optString("arabica_percent").toIntOrNull()
                            val savedRobusta = if (saved.isNull("robusta_percent")) null else saved.optString("robusta_percent").toIntOrNull()
                            val expectedArabica = if (groupCode == "coffee") arabica.takeIf { it.isNotBlank() }?.toIntOrNull() else null
                            val expectedRobusta = if (groupCode == "coffee") robusta.takeIf { it.isNotBlank() }?.toIntOrNull() else null
                            val expectedSpecies = if (groupCode == "coffee" && productType == "single_origin") species else ""
                            if (
                                saved.optString("organization_id") != orgId ||
                                saved.optString("name") != name.trim() ||
                                saved.optString("group_code") != groupCode ||
                                saved.optString("product_type") != productType ||
                                saved.optString("sku", "") != sku.trim() ||
                                saved.optString("species", "") != expectedSpecies ||
                                saved.optString("origin_name", "") != originName.trim() ||
                                saved.optString("origin_country", "") != originCountry.trim() ||
                                savedArabica != expectedArabica ||
                                savedRobusta != expectedRobusta ||
                                saved.optString("grade", "") != grade.trim() ||
                                saved.optString("default_unit") != "kg" ||
                                saved.optString("description", "") != description.trim() ||
                                saved.optBoolean("is_active", true) != isActive
                            ) {
                                throw IllegalStateException("بازخوانی یکی از مشخصات، ترکیب، خاستگاه، کد یا وضعیت محصول با پیش‌نمایش مطابقت ندارد.")
                            }
                            store.clearNativeDrafts(userId, formKey)
                            onSaved()
                        } catch (e: Exception) {
                            error = e.message ?: "ذخیره محصول ناموفق بود."
                            preview = false
                        } finally { busy = false }
                    }
                }) { Text(if (busy) "در حال ذخیره…" else "تأیید نهایی و ذخیره") }
            }
        },
        dismissButton = { TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-75", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-37", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = onDismiss) { Text("بستن") } }
    )
}


@Composable
private fun SalesNativeScreen(
    cafes: JSONArray,
    products: JSONArray,
    prices: JSONArray,
    invoices: JSONArray,
    invoiceItems: JSONArray,
    organizationId: String?,
    userId: String,
    store: SecureSessionStore,
    refreshKey: Int,
    canManage: Boolean,
    featuresReady: Boolean,
    api: ApiClient,
    workflow: JSONObject?,
    onOpenRelated: (String) -> Unit,
    preselectedCafeId: String?,
    onInvoiceFlowFinished: () -> Unit,
    onRefresh: () -> Unit
) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    var createInvoice by remember(userId, preselectedCafeId) { mutableStateOf(!preselectedCafeId.isNullOrBlank()) }
    var voidInvoice by remember(userId) { mutableStateOf<JSONObject?>(null) }
    var targetDialog by remember(userId) { mutableStateOf(false) }
    var targetSetting by remember { mutableStateOf<JSONObject?>(null) }
    var monthlyActual by remember { mutableStateOf<Double?>(null) }
    var targetProgressError by remember { mutableStateOf("") }
    var pdfBusyId by remember { mutableStateOf("") }
    var error by remember { mutableStateOf("") }
    val sessionStore = remember(context) { SecureSessionStore(context) }
    var pdfDirectoryUri by remember(userId) { mutableStateOf(sessionStore.pdfDirectoryUri(userId)) }
    var pendingPdfDownload by remember { mutableStateOf<NativePdfDownload?>(null) }
    var showPdfSaveConfirmation by remember { mutableStateOf(false) }
    var pdfSaveStatus by remember { mutableStateOf("") }
    var pdfSaving by remember { mutableStateOf(false) }
    val createPdfLauncher = rememberLauncherForActivityResult(ActivityResultContracts.CreateDocument("application/pdf")) { uri ->
        val pending = pendingPdfDownload
        if (uri == null || pending == null) {
            if (pending != null) pdfSaveStatus = "انتخاب محل ذخیره لغو شد؛ فایلی ذخیره نشد."
            pendingPdfDownload = null
        } else {
            scope.launch {
                pdfSaving = true
                try {
                    downloadPdfToUri(context, pending.signedUrl, uri)
                    pdfSaveStatus = "فایل PDF در دستگاه ذخیره شد."
                } catch (e: Exception) {
                    pdfSaveStatus = "ذخیره PDF ناموفق بود: ${e.message ?: "خطای نامشخص"}"
                } finally {
                    pendingPdfDownload = null
                    pdfSaving = false
                }
            }
        }
    }
    val choosePdfDirectoryLauncher = rememberLauncherForActivityResult(ActivityResultContracts.OpenDocumentTree()) { uri ->
        if (uri == null) {
            pdfSaveStatus = "انتخاب پوشه ذخیره لغو شد."
        } else {
            try {
                val flags = Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
                context.contentResolver.takePersistableUriPermission(uri, flags)
                sessionStore.setPdfDirectoryUri(userId, uri.toString())
                pdfDirectoryUri = uri.toString()
                pdfSaveStatus = "پوشه ذخیره PDF برای همین دستگاه و حساب ثبت شد."
            } catch (e: Exception) {
                pdfSaveStatus = "ثبت مجوز پوشه ناموفق بود: ${e.message ?: "خطای نامشخص"}"
            }
        }
    }
    fun requestSalesArchivePdf(fromDate: String, toDate: String, cafeId: String?) {
        if (organizationId.isNullOrBlank()) { error = "سازمان فعال برای PDF مشخص نیست."; return }
        pdfBusyId = "sales-archive"
        error = ""
        scope.launch {
            try {
                val args = JSONObject().put("p_organization_id", organizationId)
                    .put("p_from_date", fromDate).put("p_to_date", toDate)
                    .put("p_cafe_id", cafeId ?: JSONObject.NULL)
                val request = api.rpc("request_taj_sales_report_pdf", args)
                val documentId = request.optString("document_id").ifBlank { request.optString("id") }
                if (documentId.isBlank()) throw IllegalStateException("شناسه سند گزارش فروش برنگشت.")
                var document: JSONObject? = null
                for (attempt in 0 until 90) {
                    val rows = api.read("taj.sales", "generated_documents", 1, JSONObject().put("id", documentId))
                    document = rows.optJSONObject(0)
                    when (document?.optString("status")) {
                        "ready" -> break
                        "failed" -> throw IllegalStateException(document?.optString("error_message")?.ifBlank { "تولید PDF گزارش فروش ناموفق بود." } ?: "تولید PDF گزارش فروش ناموفق بود.")
                    }
                    delay(1000)
                }
                if (document?.optString("status") != "ready") throw IllegalStateException("PDF گزارش فروش هنوز آماده نیست؛ دوباره وضعیت را بررسی کن.")
                val signed = api.edgeFunction("taj-pdf-worker", JSONObject().put("action", "signed_url").put("document_id", documentId))
                val url = signed.optString("signed_url")
                if (url.isBlank()) throw IllegalStateException("لینک امن PDF گزارش فروش دریافت نشد.")
                pendingPdfDownload = NativePdfDownload(
                    signedUrl = url,
                    fileName = uniqueNativePdfFileName(document?.optString("file_name").orEmpty().ifBlank { "alfa-dragon-sales-report-$fromDate-$toDate.pdf" })
                )
                showPdfSaveConfirmation = true
            } catch (e: Exception) {
                error = e.message ?: "دریافت PDF گزارش فروش ناموفق بود."
            } finally { pdfBusyId = "" }
        }
    }

    val todayTehran = remember { LocalDate.now(ZoneId.of("Asia/Tehran")) }
    val jalaliParts = remember { JalaliCalendar.fromGregorian(todayTehran).split("/") }
    val jalaliYear = jalaliParts[0].toInt()
    val jalaliMonth = jalaliParts[1].toInt()
    val monthStart = JalaliCalendar.toGregorian("%04d/%02d/01".format(jalaliYear, jalaliMonth)).toString()
    val nextMonthYear = if (jalaliMonth == 12) jalaliYear + 1 else jalaliYear
    val nextMonthNumber = if (jalaliMonth == 12) 1 else jalaliMonth + 1
    val nextMonthStart = JalaliCalendar.toGregorian("%04d/%02d/01".format(nextMonthYear, nextMonthNumber)).toString()

    LaunchedEffect(organizationId, userId, featuresReady, refreshKey) {
        if (featuresReady && !organizationId.isNullOrBlank() && userId.isNotBlank()) {
            try {
                val rows = api.read("taj.sales", "taj_sales_targets", 1, JSONObject()
                    .put("organization_id", organizationId).put("user_id", userId)
                    .put("jalali_year", jalaliYear).put("jalali_month", jalaliMonth))
                targetSetting = rows.optJSONObject(0)
                val progress = api.rpc("get_taj_sales_target_progress", JSONObject()
                    .put("p_organization_id", organizationId).put("p_start_date", monthStart)
                    .put("p_next_date", nextMonthStart).put("p_today", todayTehran.toString()))
                monthlyActual = progress.optDouble("month_total_toman", 0.0)
                targetProgressError = ""
            } catch (e: Exception) {
                monthlyActual = null
                targetProgressError = e.message ?: "محاسبه تارگت در دسترس نیست."
            }
        }
    }

    Column(Modifier.fillMaxSize()) {
        NativeSpecializedWorkflowNavigator("taj.sales", workflow, store, userId, onOpenRelated)
        Text("فروش و فاکتورهای TAJ", style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Bold)
        Text("فاکتورهای ثبت‌شده: ${invoices.length()}", style = MaterialTheme.typography.bodySmall)
        if (featuresReady) {
            Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-9", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                Column(Modifier.padding(12.dp)) {
                    Text("تارگت فروش ماهانه • $jalaliYear/$jalaliMonth", fontWeight = FontWeight.SemiBold)
                    Text("فروش قطعی: ${monthlyActual?.let { moneyToman(it) } ?: "محاسبه نشده"}")
                    val target = targetSetting?.optDouble("target_amount_toman", 0.0) ?: 0.0
                    Text(
                        if (target > 0 && monthlyActual != null)
                            "هدف: ${moneyToman(target)} • تحقق: ${"%.1f".format(monthlyActual!! / target * 100)}٪"
                        else if (target > 0) "هدف: ${moneyToman(target)} • درصد تحقق: —"
                        else "برای این ماه تارگتی ثبت نشده است."
                    )
                    if (targetProgressError.isNotBlank()) Text(targetProgressError, style = MaterialTheme.typography.labelSmall)
                    if (canManage) OutlinedButton(onClick = {
                        targetDialog = true
                        store.setLastNativeDialog(userId, "taj.sales", "sales_target")
                    }, modifier = Modifier.fillMaxWidth()) {
                        Text(if (target > 0) "ویرایش تارگت ماه" else "ثبت تارگت ماه")
                    }
                    if (canManage && store.hasNativeDraft(userId, "sales-target:$jalaliYear:$jalaliMonth:")) {
                        TextButton(onClick = {
                            targetDialog = true
                            store.setLastNativeDialog(userId, "taj.sales", "sales_target")
                        }, modifier = Modifier.fillMaxWidth()) { Text("ادامه پیش‌نویس تارگت ماه") }
                    }
                }
            }
        } else {
            Text("تارگت، PDF و ابطال پس از اجرای مهاجرت دیتابیس فعال می‌شوند.", style = MaterialTheme.typography.labelSmall)
        }
        Spacer(Modifier.height(8.dp))
        OutlinedButton(
            onClick = { choosePdfDirectoryLauncher.launch(null) },
            modifier = Modifier.fillMaxWidth()
        ) { Text(if (pdfDirectoryUri.isNullOrBlank()) "تنظیم پوشه ذخیره PDF (یک‌بار)" else "تغییر پوشه ذخیره PDF") }
        Text(
            pdfSaveStatus.ifBlank {
                if (pdfDirectoryUri.isNullOrBlank()) "بدون پوشه ثابت، Android برای هر PDF محل ذخیره را جداگانه می‌پرسد."
                else "پوشه ذخیره PDF برای این دستگاه تنظیم شده است؛ هر بار تأیید جداگانه نمایش داده می‌شود."
            },
            style = MaterialTheme.typography.labelSmall
        )
        NativeSalesArchive(
            cafes = cafes,
            invoicesPreview = invoices,
            invoiceItemsPreview = invoiceItems,
            api = api,
            onRequestPdf = { from, to, cafeId -> requestSalesArchivePdf(from, to, cafeId) }
        )
        Button(
            onClick = { createInvoice = true; store.setLastNativeDialog(userId, "taj.sales", "invoice") },
            enabled = canManage && cafes.length() > 0 && products.length() > 0 && prices.length() > 0,
            modifier = Modifier.fillMaxWidth()
        ) { Text("ایجاد فاکتور جدید") }
        if (canManage && store.hasNativeDraft(userId, "invoice:")) {
            val draftCustomerId = store.nativeDraft(userId, "invoice:customer_id").orEmpty()
            val draftCustomerName = (0 until cafes.length()).mapNotNull { cafes.optJSONObject(it) }
                .firstOrNull { it.optString("id") == draftCustomerId }?.optString("name").orEmpty()
            val draftDate = store.nativeDraft(userId, "invoice:issue_date").orEmpty()
            TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-80", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-39", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { createInvoice = true; store.setLastNativeDialog(userId, "taj.sales", "invoice") }) {
                Text("پیش‌نویس فاکتور • " + (draftCustomerName.ifBlank { "مشتری انتخاب‌نشده" }) + (draftDate.takeIf { it.isNotBlank() }?.let { " • $it" } ?: ""))
            }
        }
        Text("سوابق فاکتورها و جزئیات سفارش‌ها فقط از پنجره مستقل آرشیو فروش باز می‌شوند.", style = MaterialTheme.typography.bodySmall)
        if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
    }
    if (createInvoice) {
        SalesInvoiceDialog(
            cafes = cafes, products = products, prices = prices,
            organizationId = organizationId, store = store, userId = userId, api = api,
            initialCafeId = preselectedCafeId,
            onDismiss = { createInvoice = false; store.setLastNativeDialog(userId, "taj.sales", null); onInvoiceFlowFinished() },
            onSaved = { createInvoice = false; store.setLastNativeDialog(userId, "taj.sales", null); store.clearNativeDrafts(userId, "invoice:"); onInvoiceFlowFinished(); onRefresh() }
        )
    }
    voidInvoice?.let { invoice ->
        InvoiceVoidDialog(
            invoice, store, userId, api,
            onDismiss = {
                voidInvoice = null
                store.setLastNativeDialog(userId, "taj.sales", null)
                store.setLastNativeDialogPayload(userId, "taj.sales", null)
            },
            onSaved = {
                voidInvoice = null
                store.setLastNativeDialog(userId, "taj.sales", null)
                store.setLastNativeDialogPayload(userId, "taj.sales", null)
                store.clearNativeDrafts(userId, "invoice-void:${invoice.optString("id")}:")
                onRefresh()
            }
        )
    }
    if (targetDialog && !organizationId.isNullOrBlank() && userId.isNotBlank()) {
        SalesTargetDialog(
            organizationId = organizationId, userId = userId, store = store,
            jalaliYear = jalaliYear, jalaliMonth = jalaliMonth,
            monthStart = monthStart, nextMonthStart = nextMonthStart,
            currentAmount = targetSetting?.optDouble("target_amount_toman", 0.0) ?: 0.0,
            api = api,
            onDismiss = {
                targetDialog = false
                store.setLastNativeDialog(userId, "taj.sales", null)
            },
            onSaved = {
                targetDialog = false
                store.setLastNativeDialog(userId, "taj.sales", null)
                store.clearNativeDrafts(userId, "sales-target:$jalaliYear:$jalaliMonth:")
                onRefresh()
            }
        )
    }
    if (showPdfSaveConfirmation && pendingPdfDownload != null) {
        val pending = pendingPdfDownload!!
        AlertDialog(
            onDismissRequest = {
                if (!pdfSaving) {
                    showPdfSaveConfirmation = false
                    pendingPdfDownload = null
                    pdfSaveStatus = "ذخیره PDF لغو شد."
                }
            },
            title = { NativeDialogTitle("تأیید دانلود PDF") {
                if (!pdfSaving) {
                    showPdfSaveConfirmation = false
                    pendingPdfDownload = null
                    pdfSaveStatus = "ذخیره PDF لغو شد."
                }
            } },
            text = {
                Text(
                    if (pdfDirectoryUri.isNullOrBlank())
                        "با تأیید، پنجره سیستم Android برای انتخاب محل ذخیره فایل «${pending.fileName}» باز می‌شود."
                    else
                        "با تأیید، فایل «${pending.fileName}» در پوشه‌ای که قبلاً برای این دستگاه انتخاب کرده‌ای ذخیره می‌شود."
                )
            },
            confirmButton = {
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-81", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-40", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), enabled = !pdfSaving, onClick = {
                    showPdfSaveConfirmation = false
                    val folder = pdfDirectoryUri
                    if (folder.isNullOrBlank()) {
                        createPdfLauncher.launch(pending.fileName)
                    } else {
                        scope.launch {
                            pdfSaving = true
                            try {
                                downloadPdfToDirectory(context, Uri.parse(folder), pending)
                                pdfSaveStatus = "فایل PDF با موفقیت در پوشه انتخاب‌شده ذخیره شد."
                            } catch (e: SecurityException) {
                                sessionStore.setPdfDirectoryUri(userId, null)
                                pdfDirectoryUri = null
                                pdfSaveStatus = "مجوز پوشه قبلی لغو شده است؛ پوشه را دوباره تنظیم کن یا در دانلود بعدی از انتخاب‌گر Android استفاده کن."
                            } catch (e: Exception) {
                                pdfSaveStatus = "ذخیره PDF ناموفق بود: ${e.message ?: "خطای نامشخص"}"
                            } finally {
                                pendingPdfDownload = null
                                pdfSaving = false
                            }
                        }
                    }
                }) { Text(if (pdfSaving) "در حال ذخیره…" else "تأیید و ذخیره") }
            },
            dismissButton = {
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-82", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-41", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), enabled = !pdfSaving, onClick = {
                    showPdfSaveConfirmation = false
                    pendingPdfDownload = null
                    pdfSaveStatus = "ذخیره PDF لغو شد."
                }) { Text("لغو") }
            }
        )
    }
}


private data class NativePdfDownload(val signedUrl: String, val fileName: String)

private fun safeNativePdfFileName(value: String): String {
    val cleaned = value.replace(Regex("""[\\/:*?"<>|]"""), "-").trim().take(120)
    return if (cleaned.endsWith(".pdf", ignoreCase = true)) cleaned else "$cleaned.pdf"
}

private fun uniqueNativePdfFileName(value: String): String {
    val safe = safeNativePdfFileName(value)
    val stem = safe.removeSuffix(".pdf")
    return "$stem-${System.currentTimeMillis()}-${UUID.randomUUID().toString().take(8)}.pdf"
}

private suspend fun downloadPdfToUri(context: Context, signedUrl: String, destination: Uri) = withContext(Dispatchers.IO) {
    require(signedUrl.startsWith("https://", ignoreCase = true)) { "لینک امن PDF معتبر نیست." }
    val connection = (URL(signedUrl).openConnection() as HttpURLConnection).apply {
        connectTimeout = 20_000
        readTimeout = 60_000
        requestMethod = "GET"
    }
    try {
        val status = connection.responseCode
        if (status !in 200..299) throw IllegalStateException("دریافت PDF ناموفق بود (HTTP $status).")
        val contentType = connection.contentType.orEmpty()
        if (contentType.isNotBlank() && !contentType.contains("pdf", true) && !contentType.contains("octet-stream", true)) {
            throw IllegalStateException("فایل دریافتی از میزبان PDF نیست.")
        }
        connection.inputStream.use { input ->
            val output = context.contentResolver.openOutputStream(destination, "wt")
                ?: throw IllegalStateException("Android اجازه نوشتن در محل انتخاب‌شده را نداد.")
            output.use { input.copyTo(it) }
        }
    } finally {
        connection.disconnect()
    }
}

private suspend fun downloadPdfToDirectory(context: Context, treeUri: Uri, pending: NativePdfDownload) {
    withContext(Dispatchers.IO) {
        val documentId = DocumentsContract.getTreeDocumentId(treeUri)
        val parentUri = DocumentsContract.buildDocumentUriUsingTree(treeUri, documentId)
        val destination = DocumentsContract.createDocument(
            context.contentResolver,
            parentUri,
            "application/pdf",
            safeNativePdfFileName(pending.fileName)
        ) ?: throw IllegalStateException("ساخت فایل در پوشه انتخاب‌شده ممکن نشد.")
        downloadPdfToUri(context, pending.signedUrl, destination)
    }
}

@Composable
private fun SalesInvoiceDialog(
    cafes: JSONArray,
    products: JSONArray,
    prices: JSONArray,
    organizationId: String?,
    store: SecureSessionStore,
    userId: String,
    api: ApiClient,
    initialCafeId: String? = null,
    onDismiss: () -> Unit,
    onSaved: () -> Unit
) {
    val scope = rememberCoroutineScope()
    val formKey = "invoice"
    val cafeList = (0 until cafes.length()).mapNotNull { cafes.optJSONObject(it) }
    val productList = (0 until products.length()).mapNotNull { products.optJSONObject(it) }.filter { it.optBoolean("is_active", true) }
    val priceList = (0 until prices.length()).mapNotNull { prices.optJSONObject(it) }
    val defaultProductId = productList.firstOrNull()?.optString("id").orEmpty()
    val defaultPriceId = priceList.firstOrNull { it.optString("product_id") == defaultProductId && it.optBoolean("is_current", false) }?.optString("id").orEmpty()
    val defaultItemsJson = remember(defaultProductId, defaultPriceId) {
        JSONArray().put(JSONObject().put("product_id", defaultProductId).put("price_id", defaultPriceId).put("quantity", "1")).toString()
    }
    var cafeId by rememberNativeDraftText(store, userId, formKey, "customer_id", initialCafeId?.takeIf { id -> cafeList.any { it.optString("id") == id } } ?: cafeList.firstOrNull()?.optString("id").orEmpty())
    var itemsJson by rememberNativeDraftText(store, userId, formKey, "items", defaultItemsJson)
    val todayJalali = remember { JalaliCalendar.fromGregorian(LocalDate.now(ZoneId.of("Asia/Tehran"))) }
    var issueDate by rememberNativeDraftText(store, userId, formKey, "issue_date", todayJalali)
    var deliveryDate by rememberNativeDraftText(store, userId, formKey, "delivery_date", todayJalali)
    val invoiceIssueIso = runCatching { JalaliCalendar.toGregorian(issueDate).toString() }.getOrNull()
    var discount by rememberNativeDraftText(store, userId, formKey, "discount", "0")
    var tax by rememberNativeDraftText(store, userId, formKey, "tax", "0")
    var notes by rememberNativeDraftText(store, userId, formKey, "notes", "")
    var cafeMenu by remember { mutableStateOf(false) }
    var openProductIndex by remember { mutableStateOf(-1) }
    var openPriceIndex by remember { mutableStateOf(-1) }
    var preview by remember { mutableStateOf(false) }
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }

    val invoiceLines = remember(itemsJson) {
        runCatching {
            val parsed = JSONArray(itemsJson)
            (0 until parsed.length()).mapNotNull { parsed.optJSONObject(it)?.let { row -> JSONObject(row.toString()) } }
        }.getOrDefault(emptyList()).ifEmpty {
            listOf(JSONObject().put("product_id", defaultProductId).put("price_id", defaultPriceId).put("quantity", "1"))
        }
    }
    val selectedCafe = cafeList.firstOrNull { it.optString("id") == cafeId }

    fun normalizeNumber(value: String): String =
        value.replace("٬", "").replace(",", "").replace(" ", "")
            .replace('۰','0').replace('۱','1').replace('۲','2').replace('۳','3').replace('۴','4')
            .replace('۵','5').replace('۶','6').replace('۷','7').replace('۸','8').replace('۹','9')

    fun parseAmount(value: String): java.math.BigDecimal? = normalizeNumber(value).toBigDecimalOrNull()

    fun writeLines(rows: List<JSONObject>) {
        itemsJson = JSONArray().apply { rows.forEach { put(JSONObject(it.toString())) } }.toString()
        preview = false
        error = ""
    }

    fun updateLine(index: Int, update: (JSONObject) -> Unit) {
        val rows = invoiceLines.map { JSONObject(it.toString()) }.toMutableList()
        if (index !in rows.indices) return
        update(rows[index])
        writeLines(rows)
    }

    fun addLine() {
        if (invoiceLines.size >= 50) return
        val productId = productList.firstOrNull()?.optString("id").orEmpty()
        val priceId = priceList.firstOrNull { it.optString("product_id") == productId && it.optBoolean("is_current", false) }?.optString("id").orEmpty()
        writeLines(invoiceLines + JSONObject().put("product_id", productId).put("price_id", priceId).put("quantity", "1"))
    }

    fun removeLine(index: Int) {
        if (invoiceLines.size <= 1 || index !in invoiceLines.indices) return
        writeLines(invoiceLines.filterIndexed { rowIndex, _ -> rowIndex != index })
    }

    val resolvedLines = invoiceLines.map { row ->
        val product = productList.firstOrNull { it.optString("id") == row.optString("product_id") }
        val rawPrice = priceList.firstOrNull { it.optString("id") == row.optString("price_id") && it.optString("product_id") == row.optString("product_id") }
        val effectiveFrom = rawPrice?.optString("effective_from").orEmpty().take(10)
        val effectiveTo = rawPrice?.optString("effective_to").orEmpty().take(10).takeUnless { it.isBlank() || it == "null" }
        val price = rawPrice?.takeIf { invoiceIssueIso != null && effectiveFrom.isNotBlank() && effectiveFrom <= invoiceIssueIso && (effectiveTo == null || effectiveTo >= invoiceIssueIso) }
        val quantity = parseAmount(row.optString("quantity"))
        val unitPrice = price?.optString("price")?.toBigDecimalOrNull()
        val lineTotal = if (quantity != null && unitPrice != null) quantity.multiply(unitPrice) else null
        Triple(product, price, lineTotal)
    }
    val lineCurrencies = resolvedLines.mapNotNull { it.second?.optString("currency")?.takeIf { currency -> currency.isNotBlank() } }.distinct()
    val currency = lineCurrencies.singleOrNull().orEmpty()
    val subtotal = resolvedLines.mapNotNull { it.third }.fold(java.math.BigDecimal.ZERO) { total, value -> total.add(value) }
    val discountAmount = parseAmount(discount)
    val taxAmount = parseAmount(tax)
    val allLinesValid = invoiceLines.isNotEmpty() && invoiceLines.size <= 50 && invoiceLines.indices.all { index ->
        val row = invoiceLines[index]
        val item = resolvedLines[index]
        item.first != null && item.second != null && item.third != null &&
            parseAmount(row.optString("quantity"))?.let { it > java.math.BigDecimal.ZERO } == true
    } && lineCurrencies.size == 1
    val amountsValid = discountAmount != null && taxAmount != null &&
        discountAmount >= java.math.BigDecimal.ZERO && taxAmount >= java.math.BigDecimal.ZERO &&
        discountAmount <= subtotal
    val datesValid = runCatching {
        val issue = JalaliCalendar.toGregorian(issueDate)
        val delivery = JalaliCalendar.toGregorian(deliveryDate)
        !delivery.isBefore(issue)
    }.getOrDefault(false)
    val finalTotal = subtotal.subtract(discountAmount ?: java.math.BigDecimal.ZERO).add(taxAmount ?: java.math.BigDecimal.ZERO)
    val previewReady = cafeId.isNotBlank() && allLinesValid && amountsValid && datesValid && currency.isNotBlank()

    AlertDialog(
        onDismissRequest = onDismiss,
        title = { NativeDialogTitle("ثبت فاکتور جدید TAJ", onDismiss) },
        text = {
            Column(Modifier.height(520.dp).verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                Text("مشتری", fontWeight = FontWeight.SemiBold)
                Box {
                    OutlinedButton(onClick = { cafeMenu = true }, modifier = Modifier.fillMaxWidth()) { Text(selectedCafe?.optString("name") ?: "انتخاب مشتری") }
                    DropdownMenu(expanded = cafeMenu, onDismissRequest = { cafeMenu = false }) {
                        cafeList.forEach { cafe ->
                            DropdownMenuItem(text = { Text(cafe.optString("name")) }, onClick = {
                                cafeId = cafe.optString("id")
                                cafeMenu = false
                                preview = false
                            })
                        }
                    }
                }
                Text("اقلام فاکتور", fontWeight = FontWeight.SemiBold)
                invoiceLines.forEachIndexed { index, line ->
                    val productId = line.optString("product_id")
                    val selectedProduct = productList.firstOrNull { it.optString("id") == productId }
                    val selectedPrice = priceList.firstOrNull { it.optString("id") == line.optString("price_id") && it.optString("product_id") == productId }
                    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-10", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                        Column(Modifier.padding(10.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.SpaceBetween) {
                                Text("قلم " + (index + 1), fontWeight = FontWeight.SemiBold)
                                if (invoiceLines.size > 1) TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-84", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-42", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { removeLine(index) }, enabled = !busy) { Text("حذف قلم") }
                            }
                            Box {
                                OutlinedButton(onClick = { openProductIndex = index }, modifier = Modifier.fillMaxWidth()) {
                                    Text(selectedProduct?.optString("name") ?: "انتخاب محصول")
                                }
                                DropdownMenu(expanded = openProductIndex == index, onDismissRequest = { openProductIndex = -1 }) {
                                    productList.forEach { product ->
                                        DropdownMenuItem(text = { Text(product.optString("name")) }, onClick = {
                                            val nextProductId = product.optString("id")
                                            val nextPriceId = priceList.firstOrNull { it.optString("product_id") == nextProductId }?.optString("id").orEmpty()
                                            updateLine(index) {
                                                it.put("product_id", nextProductId)
                                                it.put("price_id", nextPriceId)
                                            }
                                            openProductIndex = -1
                                        })
                                    }
                                }
                            }
                            Box {
                                OutlinedButton(onClick = { openPriceIndex = index }, modifier = Modifier.fillMaxWidth()) {
                                    Text(selectedPrice?.let { it.optString("price") + " " + it.optString("currency") + " • " + it.optString("price_label") } ?: "انتخاب نسخه قیمت معتبر در تاریخ صدور")
                                }
                                DropdownMenu(expanded = openPriceIndex == index, onDismissRequest = { openPriceIndex = -1 }) {
                                    priceList.filter { version ->
                                        val from = version.optString("effective_from").take(10)
                                        val to = version.optString("effective_to").take(10).takeUnless { it.isBlank() || it == "null" }
                                        version.optString("product_id") == productId && invoiceIssueIso != null && from.isNotBlank() && from <= invoiceIssueIso && (to == null || to >= invoiceIssueIso)
                                    }.forEach { version ->
                                        DropdownMenuItem(text = { Text(version.optString("price") + " " + version.optString("currency") + " • " + version.optString("price_label")) }, onClick = {
                                            updateLine(index) { it.put("price_id", version.optString("id")) }
                                            openPriceIndex = -1
                                        })
                                    }
                                }
                            }
                            OutlinedTextField(
                                line.optString("quantity"),
                                { value -> updateLine(index) { it.put("quantity", value) } },
                                label = { Text("مقدار (کیلوگرم)") },
                                modifier = Modifier.fillMaxWidth(),
                                singleLine = true
                            )
                            val lineTotal = resolvedLines.getOrNull(index)?.third
                            if (lineTotal != null) Text("جمع این قلم: " + lineTotal.toPlainString() + " " + currency, style = MaterialTheme.typography.bodySmall)
                        }
                    }
                }
                OutlinedButton(onClick = { addLine() }, enabled = invoiceLines.size < 50 && !busy, modifier = Modifier.fillMaxWidth()) { Text("＋ افزودن قلم جدید") }
                OutlinedTextField(issueDate, { issueDate = it; preview = false }, label = { Text("تاریخ صدور — شمسی") }, modifier = Modifier.fillMaxWidth())
                OutlinedTextField(deliveryDate, { deliveryDate = it; preview = false }, label = { Text("تاریخ تحویل — شمسی") }, modifier = Modifier.fillMaxWidth())
                OutlinedTextField(discount, { discount = it; preview = false }, label = { Text("تخفیف (" + currency + ")") }, modifier = Modifier.fillMaxWidth())
                OutlinedTextField(tax, { tax = it; preview = false }, label = { Text("مالیات (" + currency + ")") }, modifier = Modifier.fillMaxWidth())
                OutlinedTextField(notes, { notes = it; preview = false }, label = { Text("توضیحات فاکتور") }, modifier = Modifier.fillMaxWidth(), minLines = 2)
                if (preview) Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-11", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                    Column(Modifier.padding(10.dp), verticalArrangement = Arrangement.spacedBy(3.dp)) {
                        Text("پیش‌نمایش فاکتور", fontWeight = FontWeight.Bold)
                        Text("مشتری: " + (selectedCafe?.optString("name") ?: ""))
                        resolvedLines.forEachIndexed { index, item ->
                            val line = invoiceLines[index]
                            Text((index + 1).toString() + ". " + item.first?.optString("name").orEmpty() + " • " + line.optString("quantity") + " kg • " + item.second?.optString("price").orEmpty() + " " + currency + " • جمع: " + (item.third?.toPlainString() ?: "—"))
                        }
                        Text("جمع اقلام: " + subtotal.toPlainString() + " " + currency)
                        Text("تخفیف: " + discount + " • مالیات: " + tax)
                        Text("مبلغ نهایی: " + finalTotal.toPlainString() + " " + currency, fontWeight = FontWeight.Bold)
                        Text("تاریخ صدور: " + issueDate + " • تاریخ تحویل: " + deliveryDate)
                    }
                }
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        },
        confirmButton = {
            if (!preview) {
                Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-88", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    if (previewReady) {
                        preview = true
                        error = ""
                    } else {
                        error = "مشتری، حداقل یک قلم معتبر، نسخه قیمت جاری با ارز یکسان، مقدار مثبت، تخفیف/مالیات معتبر و تاریخ‌های درست را بررسی کن."
                    }
                }, enabled = !busy) { Text("پیش‌نمایش") }
            } else Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-89", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), enabled = !busy && previewReady, onClick = {
                val orgId = organizationId
                if (orgId.isNullOrBlank()) { error = "سازمان فعال پیدا نشد."; return@Button }
                busy = true
                scope.launch {
                    try {
                        val issue = JalaliCalendar.toGregorian(issueDate)
                        val delivery = JalaliCalendar.toGregorian(deliveryDate)
                        require(!delivery.isBefore(issue)) { "تاریخ تحویل نمی‌تواند قبل از تاریخ صدور باشد." }
                        val items = JSONArray()
                        invoiceLines.forEach { line ->
                            val quantity = parseAmount(line.optString("quantity"))
                                ?: throw IllegalArgumentException("مقدار هر قلم باید عدد معتبر باشد.")
                            require(quantity > java.math.BigDecimal.ZERO) { "مقدار هر قلم باید بیشتر از صفر باشد." }
                            val productId = line.optString("product_id")
                            val priceId = line.optString("price_id")
                            require(productList.any { it.optString("id") == productId }) { "محصول انتخاب‌شده معتبر نیست." }
                            val price = priceList.firstOrNull { it.optString("id") == priceId && it.optString("product_id") == productId }
                                ?: throw IllegalArgumentException("نسخه قیمت انتخاب‌شده برای محصول معتبر نیست.")
                            val effectiveFrom = price.optString("effective_from").take(10)
                            val effectiveTo = price.optString("effective_to").take(10).takeUnless { it.isBlank() || it == "null" }
                            require(invoiceIssueIso != null && effectiveFrom.isNotBlank() && effectiveFrom <= issue.toString() && (effectiveTo == null || effectiveTo >= issue.toString())) { "نسخه قیمت انتخاب‌شده در تاریخ صدور فاکتور معتبر نیست." }
                            require(price.optString("currency") == currency) { "ارز همه اقلام فاکتور باید یکسان باشد." }
                            items.put(JSONObject().put("product_id", productId).put("price_version_id", priceId).put("quantity", quantity))
                        }
                        val discountValue = discountAmount ?: throw IllegalArgumentException("تخفیف باید عدد معتبر باشد.")
                        val taxValue = taxAmount ?: throw IllegalArgumentException("مالیات باید عدد معتبر باشد.")
                        require(discountValue >= java.math.BigDecimal.ZERO && taxValue >= java.math.BigDecimal.ZERO) { "تخفیف و مالیات نمی‌توانند منفی باشند." }
                        require(discountValue <= subtotal) { "تخفیف نمی‌تواند از جمع اقلام بیشتر باشد." }
                        val response = api.function(
                            JSONObject().put("action", "sales_commit_invoice").put("module_key", "taj.sales")
                                .put("confirm_final_write", true).put("organization_id", orgId)
                                .put("operation_id", UUID.randomUUID().toString()).put("cafe_id", cafeId)
                                .put("issue_date", issue.toString()).put("delivery_date", delivery.toString())
                                .put("discount", discountValue).put("tax", taxValue).put("notes", notes.trim()).put("items", items)
                        )
                        val data = response.optJSONObject("data") ?: throw IllegalStateException("پاسخ ثبت فاکتور معتبر نیست.")
                        val invoice = data.optJSONObject("invoice") ?: throw IllegalStateException("اطلاعات فاکتور از سرور برنگشت.")
                        val invoiceId = invoice.optString("id")
                        if (invoiceId.isBlank()) throw IllegalStateException("شناسه فاکتور معتبر نیست.")
                        val verified = api.read("taj.sales", "invoices", 1, JSONObject().put("id", invoiceId))
                        val savedInvoice = verified.optJSONObject(0) ?: throw IllegalStateException("بازخوانی مستقل فاکتور تأیید نشد؛ دوباره ثبت نکن.")
                        val verifiedItems = api.read("taj.sales", "invoice_items", 60, JSONObject().put("invoice_id", invoiceId))
                        if (verifiedItems.length() != invoiceLines.size) throw IllegalStateException("تعداد اقلام فاکتور پس از ذخیره با پیش‌نمایش مطابقت ندارد؛ دوباره ثبت نکن.")
                        val expectedItemKeys = invoiceLines.map { line ->
                            val quantity = parseAmount(line.optString("quantity")) ?: java.math.BigDecimal.ZERO
                            line.optString("product_id") + "|" + line.optString("price_id") + "|" + quantity.stripTrailingZeros().toPlainString()
                        }.sorted()
                        val savedItemKeys = (0 until verifiedItems.length()).mapNotNull { index ->
                            verifiedItems.optJSONObject(index)?.let { row ->
                                val quantity = row.optString("quantity").toBigDecimalOrNull()?.stripTrailingZeros()?.toPlainString() ?: "invalid"
                                row.optString("product_id") + "|" + row.optString("price_version_id") + "|" + quantity
                            }
                        }.sorted()
                        if (savedItemKeys != expectedItemKeys) throw IllegalStateException("محصول، نسخه قیمت یا مقدار یکی از اقلام پس از ذخیره با پیش‌نمایش مطابقت ندارد؛ دوباره ثبت نکن.")
                        if (savedInvoice.optString("cafe_id") != cafeId || savedInvoice.optString("issue_date").take(10) != issue.toString() || savedInvoice.optString("delivery_date").take(10) != delivery.toString() || savedInvoice.optString("currency") != currency) {
                            throw IllegalStateException("مشتری، ارز یا تاریخ‌های فاکتور پس از ذخیره با پیش‌نمایش مطابقت ندارد؛ دوباره ثبت نکن.")
                        }
                        val savedSubtotal = savedInvoice.optString("subtotal").toBigDecimalOrNull()
                        val savedTotal = savedInvoice.optString("total").toBigDecimalOrNull()
                        val savedDiscount = savedInvoice.optString("discount").toBigDecimalOrNull()
                        val savedTax = savedInvoice.optString("tax").toBigDecimalOrNull()
                        if (savedSubtotal == null || savedSubtotal.compareTo(subtotal) != 0 || savedTotal == null || savedTotal.compareTo(finalTotal) != 0 ||
                            savedDiscount == null || savedDiscount.compareTo(discountValue) != 0 ||
                            savedTax == null || savedTax.compareTo(taxValue) != 0
                        ) {
                            throw IllegalStateException("جمع اقلام، تخفیف، مالیات یا مبلغ نهایی فاکتور پس از ذخیره با پیش‌نمایش مطابقت ندارد؛ دوباره ثبت نکن.")
                        }
                        store.clearNativeDrafts(userId, formKey)
                        onSaved()
                    } catch (e: Exception) {
                        error = e.message ?: "ثبت فاکتور ناموفق بود."
                        preview = false
                    } finally {
                        busy = false
                    }
                }
            }) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی و ثبت فاکتور") }
        },
        dismissButton = { TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-90", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-43", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = onDismiss) { Text("بستن") } }
    )
}

@Composable
private fun SalesTargetDialog(
    organizationId: String,
    userId: String,
    store: SecureSessionStore,
    jalaliYear: Int,
    jalaliMonth: Int,
    monthStart: String,
    nextMonthStart: String,
    currentAmount: Double,
    api: ApiClient,
    onDismiss: () -> Unit,
    onSaved: () -> Unit
) {
    val scope = rememberCoroutineScope()
    var amount by rememberNativeDraftText(
        store, userId, "sales-target:$jalaliYear:$jalaliMonth", "amount",
        if (currentAmount > 0) currentAmount.toLong().toString() else ""
    )
    var preview by remember { mutableStateOf(false) }
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { NativeDialogTitle("تارگت فروش $jalaliYear/$jalaliMonth", onDismiss) },
        text = {
            Column {
                OutlinedTextField(amount, { amount = it; preview = false }, label = { Text("مبلغ هدف به تومان") }, modifier = Modifier.fillMaxWidth())
                if (preview) Text("هدف ماه $jalaliYear/$jalaliMonth به مبلغ $amount تومان ثبت می‌شود. فقط رکورد همین حساب و همین ماه تغییر می‌کند.")
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        },
        confirmButton = {
            if (!preview) Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-91", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { preview = true }, enabled = amount.isNotBlank()) { Text("پیش‌نمایش") }
            else Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-92", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), enabled = !busy, onClick = {
                busy = true
                scope.launch {
                    try {
                        val normalized = amount.replace("٬","").replace(",","").replace(" ","")
                            .replace('۰','0').replace('۱','1').replace('۲','2').replace('۳','3').replace('۴','4')
                            .replace('۵','5').replace('۶','6').replace('۷','7').replace('۸','8').replace('۹','9').toBigDecimal()
                        require(normalized > java.math.BigDecimal.ZERO) { "مبلغ تارگت باید بیشتر از صفر باشد." }
                        val record = JSONObject().put("organization_id", organizationId).put("user_id", userId)
                            .put("jalali_year", jalaliYear).put("jalali_month", jalaliMonth)
                            .put("month_start", monthStart).put("next_month_start", nextMonthStart)
                            .put("target_amount_toman", normalized).put("is_enabled", true).put("updated_at", Instant.now().toString())
                        api.upsert("taj_sales_targets", record, "organization_id,user_id,jalali_year,jalali_month")
                        val verified = api.read("taj.sales", "taj_sales_targets", 1, JSONObject()
                            .put("organization_id", organizationId).put("user_id", userId)
                            .put("jalali_year", jalaliYear).put("jalali_month", jalaliMonth))
                        val saved = verified.optJSONObject(0)
                        if (saved == null || saved.optDouble("target_amount_toman", -1.0) != normalized.toDouble() || !saved.optBoolean("is_enabled")) {
                            throw IllegalStateException("بازخوانی مستقل تارگت با مقدار تأییدشده مطابقت ندارد.")
                        }
                        onSaved()
                    } catch (e: Exception) { error = e.message ?: "ثبت تارگت ناموفق بود."; preview = false }
                    finally { busy = false }
                }
            }) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی و ثبت تارگت") }
        },
        dismissButton = { TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-93", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-44", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = onDismiss) { Text("انصراف") } }
    )
}

@Composable
private fun InvoiceVoidDialog(
    invoice: JSONObject,
    store: SecureSessionStore,
    userId: String,
    api: ApiClient,
    onDismiss: () -> Unit,
    onSaved: () -> Unit
) {
    val scope = rememberCoroutineScope()
    var reason by rememberNativeDraftText(store, userId, "invoice-void:${invoice.optString("id")}", "reason", "")
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { NativeDialogTitle("ابطال فاکتور شماره ${invoice.optString("invoice_number")}", onDismiss) },
        text = {
            Column {
                Text("فاکتور حذف نمی‌شود؛ وضعیت آن ابطال می‌شود و سابقه اقلام حفظ خواهد شد.")
                OutlinedTextField(reason, { reason = it }, label = { Text("علت ابطال (حداقل ۵ نویسه)") }, modifier = Modifier.fillMaxWidth(), minLines = 2)
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        },
        confirmButton = {
            Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-94", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), enabled = !busy && reason.trim().length >= 5, onClick = {
                busy = true
                scope.launch {
                    try {
                        api.rpc("alfa_dragon_void_invoice", JSONObject().put("p_invoice_id", invoice.optString("id")).put("p_reason", reason.trim()).put("p_confirm", true))
                        val verified = api.read("taj.sales", "invoices", 1, JSONObject().put("id", invoice.optString("id")))
                        val row = verified.optJSONObject(0)
                        if (row?.optString("status") != "void" || row.optString("void_reason") != reason.trim()) throw IllegalStateException("بازخوانی مستقل ابطال تأیید نشد.")
                        onSaved()
                    } catch (e: Exception) { error = e.message ?: "ابطال فاکتور ناموفق بود." }
                    finally { busy = false }
                }
            }) { Text(if (busy) "در حال ابطال…" else "تأیید نهایی ابطال") }
        },
        dismissButton = { TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-95", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-45", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = onDismiss) { Text("انصراف") } }
    )
}

@Composable
private fun MissionsNativeScreen(
    missions: JSONArray,
    dailyMissions: JSONArray,
    organizationId: String?,
    territories: JSONArray,
    requirements: JSONArray,
    stops: JSONArray,
    cafes: JSONArray,
    contacts: JSONArray,
    followups: JSONArray,
    events: JSONArray,
    followupReminders: JSONArray,
    tableErrors: Map<String, String>,
    highlightMissionId: String?,
    canManage: Boolean,
    store: SecureSessionStore,
    userId: String,
    api: ApiClient,
    workflow: JSONObject?,
    onOpenRelated: (String) -> Unit,
    onVisitCafe: (JSONObject) -> Unit,
    onRefresh: () -> Unit
) {
    var clockTick by remember { mutableStateOf(System.currentTimeMillis()) }
    LaunchedEffect(Unit) {
        while (true) {
            delay(1_000)
            clockTick = System.currentTimeMillis()
        }
    }
    val missionRows = remember(missions) { (0 until missions.length()).mapNotNull { missions.optJSONObject(it) }.sortedBy { it.optString("deadline_at") } }
    val dailyMissionRows = remember(dailyMissions) { (0 until dailyMissions.length()).mapNotNull { dailyMissions.optJSONObject(it) } }
    val requirementRows = remember(requirements) { (0 until requirements.length()).mapNotNull { requirements.optJSONObject(it) } }
    val followupReminderRows = remember(followupReminders) { (0 until followupReminders.length()).mapNotNull { followupReminders.optJSONObject(it) } }
    val followupRows = remember(followups) { (0 until followups.length()).mapNotNull { followups.optJSONObject(it) } }
    val cafeRows = remember(cafes) { (0 until cafes.length()).mapNotNull { cafes.optJSONObject(it) } }
    var selectedMission by remember(userId) { mutableStateOf<JSONObject?>(null) }
    var showMissionPlanner by remember(userId) { mutableStateOf(store.lastNativeDialog(userId, "taj.missions") == "plan") }
    var selectedOutcome by remember(userId) {
        mutableStateOf(store.lastNativeDialog(userId, "taj.missions").orEmpty().removePrefix("complete_").takeIf { it in setOf("success", "failure") } ?: "success")
    }
    var detailMission by remember(userId, missions) {
        mutableStateOf(
            if (store.lastNativeDialog(userId, "taj.missions") == "detail") {
                val id = store.lastNativeDialogPayload(userId, "taj.missions")
                missionRows.firstOrNull { it.optString("id") == id }
            } else null
        )
    }
    Column(Modifier.fillMaxSize()) {
        NativeSpecializedWorkflowNavigator("taj.missions", workflow, store, userId, onOpenRelated)
        Text("مرکز مأموریت‌ها", style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Bold)
        Text("مأموریت‌ها: ${missions.length()} • توقف‌ها: ${stops.length()} • گزارش رویدادها: ${events.length()}", style = MaterialTheme.typography.bodySmall)
        if (canManage) {
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                Button(onClick = {
                    showMissionPlanner = true
                    store.setLastNativeDialog(userId, "taj.missions", "plan")
                }, modifier = Modifier.weight(1f)) { Text("＋ برنامه‌ریزی مأموریت") }
                if (store.hasNativeDraft(userId, "taj-mission-plan-v1:")) {
                    OutlinedButton(onClick = {
                        showMissionPlanner = true
                        store.setLastNativeDialog(userId, "taj.missions", "plan")
                    }, modifier = Modifier.weight(1f)) { Text("ادامه پیش‌نویس") }
                }
            }
        }
        if (tableErrors.isNotEmpty()) Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-12", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
            Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                Text("بارگذاری بخشی از اطلاعات ناموفق بود", color = MaterialTheme.colorScheme.error, fontWeight = FontWeight.SemiBold)
                tableErrors.forEach { (table, message) -> Text("$table: $message", style = MaterialTheme.typography.bodySmall) }
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-98", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-46", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = onRefresh) { Text("بارگذاری دوباره اطلاعات") }
            }
        }
        if (clockTick > 0L) Text("بررسی موعدها به‌صورت لحظه‌ای فعال است", style = MaterialTheme.typography.labelSmall)
        if (missionRows.isEmpty()) Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-13", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
            Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                Text("در حال حاضر مأموریت عملیاتی قابل نمایش وجود ندارد.", fontWeight = FontWeight.SemiBold)
                Text("مأموریت روزانه: ${dailyMissionRows.size} • نیازمندی‌ها: ${requirementRows.size} • رویدادها: ${events.length()}", style = MaterialTheme.typography.bodySmall)
                Text(if (tableErrors.isEmpty()) "اگر انتظار داری مأموریت‌های قبلی دیده شوند، داده‌ها را دوباره بارگذاری کن." else "برخی منابع با خطا روبه‌رو شده‌اند؛ جزئیات خطا در بالا آمده است.", style = MaterialTheme.typography.bodySmall)
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-99", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-47", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = onRefresh) { Text("بارگذاری دوباره اطلاعات") }
            }
        }
        LazyColumn(Modifier.weight(1f).fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            items(missionRows) { mission ->
                val missionId = mission.optString("id")
                val sourceDailyMissionId = mission.optString("source_record_id")
                    .takeIf { mission.optString("source_record_type") == "daily_missions" }.orEmpty()
                val missionStops = (0 until stops.length()).mapNotNull { stops.optJSONObject(it) }
                    .filter {
                        it.optString("mission_id") == missionId ||
                            it.optString("operation_id") == missionId ||
                            (sourceDailyMissionId.isNotBlank() && it.optString("mission_id") == sourceDailyMissionId)
                    }
                val cafeId = missionCustomerId(mission, followupRows)
                    .ifBlank { missionStops.firstOrNull()?.optString("cafe_id").orEmpty() }
                val missionCafeIds = (listOf(cafeId) + missionStops.map { it.optString("cafe_id") })
                    .filter { it.isNotBlank() }.distinct()
                val missionCustomerRows = missionCafeIds.mapNotNull { id -> cafeRows.firstOrNull { it.optString("id") == id } }
                val missionStatusLabel = when (mission.optString("status")) {
                    "planned" -> "در انتظار اجرا"
                    "in_progress" -> "در حال اجرا"
                    "awaiting_review" -> "در انتظار بازبینی"
                    "completed" -> "تکمیل‌شده"
                    "needs_followup" -> "نیازمند پیگیری"
                    "cancelled", "closed" -> "لغوشده"
                    "failed" -> "ناموفق"
                    else -> mission.optString("status").ifBlank { "نامشخص" }
                }
                val isFinal = mission.optString("status") in setOf("completed", "cancelled", "closed")
                val due = missionIsDue(mission.optString("deadline_at"))
                val eventRows = (0 until events.length()).mapNotNull { events.optJSONObject(it) }
                    .filter { it.optString("operation_id") == missionId || it.optString("entity_id") == missionId }
                Card(Modifier.fillMaxWidth().clickable {
                    detailMission = mission
                    store.setLastNativeDialog(userId, "taj.missions", "detail")
                    store.setLastNativeDialogPayload(userId, "taj.missions", missionId)
                }) {
                    Row(
                        Modifier.fillMaxWidth().padding(10.dp),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                            if (missionCustomerRows.isEmpty()) {
                                Text(mission.optString("title", "مأموریت بدون عنوان"), fontWeight = FontWeight.Bold)
                            } else {
                                missionCustomerRows.forEach { customer ->
                                    val customerContacts = (0 until contacts.length()).mapNotNull { contacts.optJSONObject(it) }
                                        .filter { it.optString("cafe_id") == customer.optString("id") }
                                    val manager = customerContacts.firstOrNull { it.optBoolean("is_primary") } ?: customerContacts.firstOrNull()
                                    val area = customer.optString("area").ifBlank { customer.optString("neighborhood") }
                                    val lines = customer.optString("coffee_lines").ifBlank { customer.optString("consumption_line") }.ifBlank { customer.optString("product_lines") }.ifBlank { customer.optString("needs_summary") }
                                    Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                        NativeDeviceProfileImage(userId, "customer", customer.optString("id"), 0)
                                        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
                                            Text(customer.optString("name"), fontWeight = FontWeight.Bold)
                                            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                                Text("مدیر: ${manager?.optString("full_name").orEmpty().ifBlank { "ثبت نشده" }}", modifier = Modifier.weight(1f), style = MaterialTheme.typography.bodySmall)
                                                Text("تماس: ${manager?.optString("phone").orEmpty().ifBlank { customer.optString("phone").ifBlank { "ثبت نشده" } }}", modifier = Modifier.weight(1f), style = MaterialTheme.typography.bodySmall)
                                            }
                                            Text("محدوده: ${area.ifBlank { "ثبت نشده" }} • لاین: ${lines.ifBlank { "ثبت نشده" }}", style = MaterialTheme.typography.bodySmall)
                                        }
                                    }
                                }
                            }
                            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                Text("ثبت: ${formatJalaliDate(mission.optString("created_at"))} • موعد: ${formatJalaliDate(mission.optString("deadline_at"))}", modifier = Modifier.weight(1f), style = MaterialTheme.typography.labelSmall)
                                Text("توضیحات: ${mission.optString("description").ifBlank { "—" }}", modifier = Modifier.weight(1f), style = MaterialTheme.typography.bodySmall)
                            }
                            Text("وضعیت: $missionStatusLabel • ${if (due && !isFinal) "موعد رسیده/گذشته" else if (isFinal) "تعیین تکلیف شده" else "در انتظار موعد"}", style = MaterialTheme.typography.labelSmall)
                            if (missionId == highlightMissionId) Text("از اعلان باز شده", color = MaterialTheme.colorScheme.primary, style = MaterialTheme.typography.labelSmall)
                            TextButton(
                                onClick = {
                                    detailMission = mission
                                    store.setLastNativeDialog(userId, "taj.missions", "detail")
                                    store.setLastNativeDialogPayload(userId, "taj.missions", missionId)
                                },
                                modifier = Modifier.fillMaxWidth()
                            ) { Text("مشاهده گزارش دقیق مأموریت") }
                        }
                        if (canManage && store.hasNativeDraft(userId, "mission-completion:$missionId:") && !isFinal) {
                            TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-101", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-49", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                                selectedMission = mission
                                selectedOutcome = store.nativeDraft(userId, "mission-completion:$missionId:outcome") ?: "success"
                                store.setLastNativeDialog(userId, "taj.missions", "complete_${selectedOutcome}")
                                store.setLastNativeDialogPayload(userId, "taj.missions", missionId)
                            }) { Text("ادامه پیش‌نویس گزارش مأموریت") }
                        }
                        if (canManage && due && !isFinal) {
                            Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(7.dp)) {
                                Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-102", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), 
                                    onClick = {
                                        selectedMission = mission
                                        selectedOutcome = "success"
                                        store.setLastNativeDialog(userId, "taj.missions", "complete_success")
                                        store.setLastNativeDialogPayload(userId, "taj.missions", missionId)
                                    },
                                    colors = androidx.compose.material3.ButtonDefaults.buttonColors(containerColor = Color(0xFF159447))
                                ) { Text("انجام شد") }
                                Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-103", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), 
                                    onClick = {
                                        selectedMission = mission
                                        selectedOutcome = "failure"
                                        store.setLastNativeDialog(userId, "taj.missions", "complete_failure")
                                        store.setLastNativeDialogPayload(userId, "taj.missions", missionId)
                                    },
                                    colors = androidx.compose.material3.ButtonDefaults.buttonColors(containerColor = Color(0xFFC62828))
                                ) { Text("انجام نشد") }
                            }
                        }
                    }
                }
            }
            item { Text("گزارش‌های ثبت‌شده مأموریت‌ها", fontWeight = FontWeight.Bold, modifier = Modifier.padding(top = 12.dp)) }
            items((0 until events.length()).mapNotNull { events.optJSONObject(it) }
                .filter { it.optString("event_type") in setOf(
                    "mission_completion_report",
                    "mission_non_execution_report",
                    "customer_followup_completed",
                    "customer_followup_non_execution_report"
                ) }
                .sortedByDescending { it.optString("created_at") }) { event ->
                val mission = missionRows.firstOrNull { it.optString("id") == event.optString("operation_id") }
                val followup = followupRows.firstOrNull {
                    it.optString("id") == event.optString("entity_id") || it.optString("id") == event.optString("operation_id")
                }
                val cafe = cafeRows.firstOrNull { it.optString("id") == followup?.optString("cafe_id") }
                val reportText = event.optJSONObject("payload")?.optString("report_text").orEmpty()
                    .ifBlank { followup?.optString("details").orEmpty() }
                Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-14", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                    Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(3.dp)) {
                        Text(mission?.optString("title").orEmpty().ifBlank { followup?.optString("title").orEmpty().ifBlank { "گزارش مأموریت" } }, fontWeight = FontWeight.SemiBold)
                        if (cafe != null) Text("مشتری: ${cafe.optString("name")}", style = MaterialTheme.typography.bodySmall)
                        Text("نوع گزارش: ${when (event.optString("event_type")) { "mission_completion_report" -> "گزارش انجام مأموریت"; "mission_non_execution_report" -> "گزارش عدم اجرای مأموریت"; "customer_followup_completed" -> "گزارش انجام پیگیری"; else -> "گزارش عدم اجرای پیگیری" }} • نتیجه: ${if (event.optString("result_status") == "succeeded") "موفق" else "ناموفق"}", style = MaterialTheme.typography.labelSmall)
                        Text("زمان ثبت: ${formatJalaliDate(event.optString("created_at"))}", style = MaterialTheme.typography.labelSmall)
                        Text(reportText.ifBlank { "متن گزارش در رکورد رویداد موجود نیست." })
                    }
                }
            }
        }
    }
    if (showMissionPlanner && canManage) {
        NativeMissionPlanDialog(
            organizationId = organizationId,
            territories = territories,
            cafes = cafes,
            store = store,
            userId = userId,
            api = api,
            onDismiss = {
                showMissionPlanner = false
                store.setLastNativeDialog(userId, "taj.missions", null)
            },
            onSaved = {
                showMissionPlanner = false
                store.setLastNativeDialog(userId, "taj.missions", null)
                onRefresh()
            }
        )
    }
    detailMission?.let { mission ->
        val missionId = mission.optString("id")
        val sourceDailyMission = dailyMissionRows.firstOrNull {
            mission.optString("source_record_type") == "daily_missions" && it.optString("id") == mission.optString("source_record_id")
        }
        val sourceDailyMissionId = sourceDailyMission?.optString("id").orEmpty()
        val relatedStops = (0 until stops.length()).mapNotNull { stops.optJSONObject(it) }
            .filter {
                it.optString("mission_id") == missionId ||
                    it.optString("operation_id") == missionId ||
                    (sourceDailyMissionId.isNotBlank() && it.optString("mission_id") == sourceDailyMissionId)
            }
        val detailCafeIds = (listOf(missionCustomerId(mission, followupRows)) +
            relatedStops.map { it.optString("cafe_id") }).filter { it.isNotBlank() }.distinct()
        val detailCafeRows = detailCafeIds.mapNotNull { id -> cafeRows.firstOrNull { it.optString("id") == id } }
        val sourceFollowup = followupRows.firstOrNull {
            mission.optString("source_record_type") == "customer_followups" && it.optString("id") == mission.optString("source_record_id")
        }
        val relatedRequirements = requirementRows.filter {
            it.optString("mission_id") == missionId ||
                it.optString("operation_id") == missionId ||
                (sourceDailyMissionId.isNotBlank() && it.optString("mission_id") == sourceDailyMissionId)
        }
        val relatedFollowupReminders = followupReminderRows.filter {
            sourceFollowup != null && it.optString("followup_id") == sourceFollowup.optString("id")
        }
        val relatedEvents = (0 until events.length()).mapNotNull { events.optJSONObject(it) }
            .filter {
                it.optString("operation_id") == missionId ||
                    it.optString("entity_id") == missionId ||
                    (sourceFollowup != null && (
                        it.optString("operation_id") == sourceFollowup.optString("id") ||
                            it.optString("entity_id") == sourceFollowup.optString("id")
                    ))
            }
        AlertDialog(
            onDismissRequest = {
                detailMission = null
                store.setLastNativeDialog(userId, "taj.missions", null)
                store.setLastNativeDialogPayload(userId, "taj.missions", null)
            },
            title = { NativeDialogTitle("گزارش دقیق مأموریت", onClose = {
                detailMission = null
                store.setLastNativeDialog(userId, "taj.missions", null)
                store.setLastNativeDialogPayload(userId, "taj.missions", null)
            }) },
            text = {
                Column(Modifier.height(460.dp).verticalScroll(rememberScrollState())) {
                    listOf("عنوان" to "title", "هدف و توضیحات" to "description", "ماژول مبدأ" to "source_module", "زیرماژول مبدأ" to "source_submodule", "نوع رکورد مبدأ" to "source_record_type", "شناسه رکورد مبدأ" to "source_record_id", "تاریخ ثبت" to "created_at", "موعد اجرا" to "deadline_at", "وضعیت" to "status", "گزارش نتیجه" to "result_text", "موارد انجام‌شده" to "achieved_items", "موارد باقی‌مانده" to "remaining_items", "یادداشت مسیر" to "route_notes").forEach { (label, key) ->
                        val value = mission.optString(key)
                        if (value.isNotBlank() && value != "null") Text("$label: ${if (key.endsWith("_at")) formatJalaliDate(value) else value}", modifier = Modifier.padding(vertical = 2.dp))
                    }
                    Text("پرونده مشتری مرتبط", fontWeight = FontWeight.Bold, modifier = Modifier.padding(top = 10.dp))
                    if (detailCafeRows.isNotEmpty()) {
                        detailCafeRows.forEach { cafe ->
                            val manager = (0 until contacts.length()).mapNotNull { contacts.optJSONObject(it) }
                                .firstOrNull { it.optString("cafe_id") == cafe.optString("id") && it.optBoolean("is_primary") }
                                ?: (0 until contacts.length()).mapNotNull { contacts.optJSONObject(it) }
                                    .firstOrNull { it.optString("cafe_id") == cafe.optString("id") }
                            Card(Modifier.fillMaxWidth().padding(vertical = 3.dp)) {
                                Column(Modifier.padding(8.dp)) {
                                    Text(cafe.optString("name"), fontWeight = FontWeight.SemiBold)
                                    Text("مدیر: ${manager?.optString("full_name").orEmpty()}")
                                    Text("شماره تماس مدیر: ${manager?.optString("phone").orEmpty()}")
                                    Text("تلفن کافه: ${cafe.optString("phone")}")
                                    Text("محدوده: ${cafe.optString("area").ifBlank { cafe.optString("neighborhood") }}")
                                    Text("نشانی: ${cafe.optString("address")}")
                                    Text("لاین مصرفی: ${cafe.optString("coffee_lines").ifBlank { cafe.optString("consumption_line") }}")
                                    Button(onClick = { onVisitCafe(cafe) }, modifier = Modifier.fillMaxWidth()) {
                                        Text("ثبت گزارش ویزیت در CRM")
                                    }
                                }
                            }
                        }
                    } else Text("پرونده مشتری مستقیماً به این مأموریت متصل نشده است.")
                    if (sourceFollowup != null) {
                        Text("اطلاعات کامل پیگیری مبدأ", fontWeight = FontWeight.SemiBold)
                        Text(sourceFollowup.toString(2))
                    }
                    if (sourceDailyMission != null) {
                        Text("اطلاعات کامل مأموریت روزانه مبدأ", fontWeight = FontWeight.SemiBold)
                        Text(sourceDailyMission.toString(2))
                    }
                    Text("یادآوری‌های مرتبط", fontWeight = FontWeight.Bold, modifier = Modifier.padding(top = 10.dp))
                    if (relatedFollowupReminders.isEmpty()) Text("یادآوری مستقلی برای پیگیری مبدأ پیدا نشد.")
                    relatedFollowupReminders.forEach { reminder -> Text(reminder.toString(2)) }
                    Text("نیازمندی‌ها و شروط مأموریت", fontWeight = FontWeight.Bold, modifier = Modifier.padding(top = 10.dp))
                    if (relatedRequirements.isEmpty()) Text("نیازمندی جداگانه‌ای برای این مأموریت ثبت نشده است.")
                    relatedRequirements.forEach { requirement -> Text(requirement.toString(2)) }
                    Text("توقف‌ها و جداول مسیر", fontWeight = FontWeight.Bold, modifier = Modifier.padding(top = 10.dp))
                    if (relatedStops.isEmpty()) Text("توقفی برای این مأموریت ثبت نشده است.")
                    relatedStops.forEach { Text(it.toString(2), modifier = Modifier.padding(vertical = 3.dp)) }
                    Text("رویدادها و گزارش‌های ثبت‌شده", fontWeight = FontWeight.Bold, modifier = Modifier.padding(top = 10.dp))
                    if (relatedEvents.isEmpty()) Text("رویداد جزئی دیگری برای این مأموریت در دسترس نیست.")
                    relatedEvents.forEach { event ->
                        Card(Modifier.fillMaxWidth().padding(vertical = 3.dp)) {
                            Column(Modifier.padding(8.dp)) {
                                Text("${event.optString("event_type")} • ${event.optString("result_status")}", fontWeight = FontWeight.SemiBold)
                                Text(formatJalaliDate(event.optString("created_at")), style = MaterialTheme.typography.labelSmall)
                                Text(event.optJSONObject("payload")?.toString(2).orEmpty())
                            }
                        }
                    }
                }
            },
            confirmButton = { TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-105", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-50", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                detailMission = null
                store.setLastNativeDialog(userId, "taj.missions", null)
                store.setLastNativeDialogPayload(userId, "taj.missions", null)
            }) { Text("بستن") } }
        )
    }
    selectedMission?.let { mission ->
        MissionCompletionDialog(
            mission = mission, store = store, userId = userId, api = api, outcome = selectedOutcome,
            onDismiss = {
                selectedMission = null
                store.setLastNativeDialog(userId, "taj.missions", null)
                store.setLastNativeDialogPayload(userId, "taj.missions", null)
            },
            onSaved = {
                selectedMission = null
                store.setLastNativeDialog(userId, "taj.missions", null)
                store.setLastNativeDialogPayload(userId, "taj.missions", null)
                store.clearNativeDrafts(userId, "mission-completion:${mission.optString("id")}:")
                onRefresh()
            }
        )
    }
}

@Composable
private fun MissionCompletionDialog(
    mission: JSONObject,
    store: SecureSessionStore,
    userId: String,
    api: ApiClient,
    outcome: String,
    onDismiss: () -> Unit,
    onSaved: () -> Unit
) {
    val scope = rememberCoroutineScope()
    var report by rememberNativeDraftText(store, userId, "mission-completion:${mission.optString("id")}", "report", "")
    var savedOutcome by rememberNativeDraftText(store, userId, "mission-completion:${mission.optString("id")}", "outcome", outcome)
    LaunchedEffect(outcome) { savedOutcome = outcome }
    var preview by remember { mutableStateOf(false) }
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    val success = outcome == "success"
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { NativeDialogTitle(if (success) "ثبت انجام مأموریت" else "ثبت عدم اجرا و ارجاع", onDismiss) },
        text = {
            Column {
                Text(mission.optString("title"))
                Text(if (success) "گزارش اجرای واقعی را وارد کن." else "علت عدم اجرا، مانع و اقدام بعدی را ثبت کن. مأموریت به وضعیت نیازمند پیگیری می‌رود.")
                OutlinedTextField(
                    report, { report = it; preview = false },
                    label = { Text(if (success) "گزارش نتیجه اجرا" else "علت عدم اجرا و گزارش ارجاع") },
                    modifier = Modifier.fillMaxWidth(), minLines = 3
                )
                if (preview) Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-15", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                    Column(Modifier.padding(10.dp)) {
                        Text("پیش‌نمایش گزارش", fontWeight = FontWeight.Bold)
                        Text(mission.optString("title"))
                        Text(if (success) "نتیجه: انجام شد" else "نتیجه: انجام نشد / نیازمند پیگیری")
                        Text(report)
                    }
                }
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        },
        confirmButton = {
            if (!preview) Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-106", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { preview = true }, enabled = report.trim().length >= 3) { Text("پیش‌نمایش") }
            else Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-107", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), 
                enabled = !busy && report.trim().length >= 3,
                colors = androidx.compose.material3.ButtonDefaults.buttonColors(containerColor = if (success) Color(0xFF159447) else Color(0xFFC62828)),
                onClick = {
                    busy = true
                    scope.launch {
                        try {
                            val missionId = mission.optString("id")
                            api.rpc(
                                "mission_hub_record_outcome",
                                JSONObject().put("p_mission_id", missionId).put("p_outcome", outcome)
                                    .put("p_explanation", report.trim()).put("p_confirm", true)
                            )
                            val verified = api.read("taj.missions", "operational_missions", 1, JSONObject().put("id", missionId))
                            val expected = if (success) "completed" else "needs_followup"
                            if (verified.optJSONObject(0)?.optString("status") != expected) {
                                throw IllegalStateException("بازخوانی مستقل وضعیت نهایی مأموریت تأیید نشد.")
                            }
                            onSaved()
                        } catch (e: Exception) { error = e.message ?: "ثبت گزارش مأموریت ناموفق بود." }
                        finally { busy = false }
                    }
                }
            ) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی گزارش") }
        },
        dismissButton = { TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-108", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-51", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = onDismiss) { Text("انصراف") } }
    )
}

@Composable
private fun ReportsNativeScreen(
    cafes: JSONArray,
    reports: JSONArray,
    invoices: JSONArray,
    followups: JSONArray,
    missions: JSONArray,
    tableErrors: Map<String, String>,
    workflow: JSONObject?,
    store: SecureSessionStore,
    userId: String,
    onOpenRelated: (String) -> Unit,
    onRefresh: () -> Unit
) {
    val context = LocalContext.current
    var pendingPdfText by remember { mutableStateOf("") }
    var exportMessage by remember { mutableStateOf("") }
    var fromDateText by remember(userId) { mutableStateOf("") }
    var toDateText by remember(userId) { mutableStateOf("") }
    var territoryFilter by remember(userId) { mutableStateOf("all") }
    var territoryMenu by remember { mutableStateOf(false) }
    var filterError by remember { mutableStateOf("") }
    val createPdfLauncher = rememberLauncherForActivityResult(ActivityResultContracts.CreateDocument("application/pdf")) { uri ->
        if (uri == null) {
            exportMessage = "ذخیره PDF لغو شد."
        } else {
            runCatching {
                val pdf = buildTajReportPdf(pendingPdfText)
                try {
                    val output = context.contentResolver.openOutputStream(uri)
                        ?: throw IllegalStateException("مسیر ذخیره PDF باز نشد.")
                    output.use { pdf.writeTo(it) }
                } finally {
                    pdf.close()
                }
            }.onSuccess {
                exportMessage = "گزارش PDF ذخیره شد."
            }.onFailure {
                exportMessage = "ذخیره PDF ناموفق بود: " + (it.message ?: "خطای نامشخص")
            }
        }
    }

    val territoryNames = (0 until reports.length()).mapNotNull { reports.optJSONObject(it)?.optString("territory_name_snapshot")?.takeIf { name -> name.isNotBlank() } }.distinct().sorted()
    val fromIso = runCatching { if (fromDateText.isBlank()) null else JalaliCalendar.toGregorian(fromDateText).toString() }.getOrNull()
    val toIso = runCatching { if (toDateText.isBlank()) null else JalaliCalendar.toGregorian(toDateText).toString() }.getOrNull()
    val rangeValid = (fromDateText.isBlank() || fromIso != null) &&
        (toDateText.isBlank() || toIso != null) &&
        (fromIso == null || toIso == null || fromIso <= toIso)
    val todayTehran = remember { LocalDate.now(ZoneId.of("Asia/Tehran")) }

    val allReports = (0 until reports.length()).mapNotNull { reports.optJSONObject(it) }
    val allInvoices = (0 until invoices.length()).mapNotNull { invoices.optJSONObject(it) }
    val allFollowups = (0 until followups.length()).mapNotNull { followups.optJSONObject(it) }
    val allMissions = (0 until missions.length()).mapNotNull { missions.optJSONObject(it) }
    val filteredReports = allReports.filter { row ->
        val date = row.optString("visit_date").take(10)
        rangeValid && (fromIso == null || date >= fromIso) && (toIso == null || date <= toIso) &&
            (territoryFilter == "all" || row.optString("territory_name_snapshot") == territoryFilter)
    }
    val filteredInvoices = allInvoices.filter { row ->
        val date = row.optString("issue_date").take(10)
        rangeValid && (fromIso == null || date >= fromIso) && (toIso == null || date <= toIso)
    }
    val filteredMissions = allMissions.filter { row ->
        val date = row.optString("deadline_at").take(10).ifBlank { row.optString("created_at").take(10) }
        rangeValid && (fromIso == null || date >= fromIso) && (toIso == null || date <= toIso)
    }
    val filteredFollowups = allFollowups.filter { row ->
        val date = row.optString("due_at").take(10)
        rangeValid && (fromIso == null || date >= fromIso) && (toIso == null || date <= toIso)
    }
    val openFollowups = filteredFollowups.count { it.optString("status") !in setOf("done", "completed", "cancelled", "closed") }
    val overdueFollowups = filteredFollowups.count { row ->
        row.optString("status") !in setOf("done", "completed", "cancelled", "closed") &&
            row.optString("due_at").take(10).isNotBlank() && row.optString("due_at").take(10) < todayTehran.toString()
    }
    val weeklyDays = (6 downTo 0).map { todayTehran.minusDays(it.toLong()) }
    val weeklyTrend = weeklyDays.map { day ->
        val iso = day.toString()
        val count = allReports.count { it.optString("visit_date").take(10) == iso }
        day to count
    }
    val cooperationCounts = (0 until cafes.length()).mapNotNull { cafes.optJSONObject(it) }
        .groupingBy { it.optString("cooperation_status").ifBlank { "active" } }.eachCount()
    val regionCounts = filteredReports.groupingBy { it.optString("territory_name_snapshot").ifBlank { "بدون محدوده" } }.eachCount()
        .toList().sortedByDescending { it.second }
    val revenueByCurrency = filteredInvoices.groupBy { it.optString("currency").ifBlank { "نامشخص" } }.mapValues { entry ->
        entry.value.mapNotNull { it.optString("total").toBigDecimalOrNull() }
            .fold(java.math.BigDecimal.ZERO) { total, amount -> total.add(amount) }
    }
    val recentActivity = buildList {
        filteredReports.forEach { row ->
            add(Triple(row.optString("visit_date").take(10), "ویزیت", row.optString("cafe_name_snapshot").ifBlank { "گزارش ویزیت" }))
        }
        filteredInvoices.forEach { row ->
            add(Triple(row.optString("issue_date").take(10), "فروش", "فاکتور " + row.optString("invoice_number") + " • " + row.optString("customer_name_snapshot")))
        }
        filteredMissions.forEach { row ->
            add(Triple(row.optString("deadline_at").take(10).ifBlank { row.optString("created_at").take(10) }, "مأموریت", row.optString("title").ifBlank { "مأموریت TAJ" }))
        }
        filteredFollowups.forEach { row ->
            add(Triple(row.optString("due_at").take(10), "پیگیری", row.optString("title").ifBlank { "پیگیری مشتری" }))
        }
    }.sortedByDescending { it.first }.take(12)

    val reportText = remember(filteredReports, filteredInvoices, filteredFollowups, filteredMissions, cafes, weeklyTrend, cooperationCounts, regionCounts, revenueByCurrency, fromDateText, toDateText, territoryFilter) {
        buildString {
            appendLine("گزارش مدیریتی TAJ")
            appendLine("تاریخ تولید: " + JalaliCalendar.fromGregorian(todayTehran))
            appendLine("بازه شمسی: " + (fromDateText.ifBlank { "ابتدای سوابق" }) + " تا " + (toDateText.ifBlank { "امروز / انتهای سوابق" }))
            appendLine("محدوده: " + if (territoryFilter == "all") "همه محدوده‌ها" else territoryFilter)
            appendLine("")
            appendLine("شاخص‌های اصلی")
            appendLine("مشتریان: " + cafes.length())
            appendLine("گزارش‌های ویزیت در فیلتر: " + filteredReports.size)
            appendLine("فاکتورهای در فیلتر: " + filteredInvoices.size)
            appendLine("مأموریت‌های در فیلتر: " + filteredMissions.size)
            appendLine("پیگیری‌های باز در فیلتر: " + openFollowups)
            appendLine("پیگیری‌های عقب‌افتاده در فیلتر: " + overdueFollowups)
            appendLine("فروش به تفکیک ارز:")
            revenueByCurrency.forEach { (currency, amount) -> appendLine(currency + ": " + amount.toPlainString()) }
            appendLine("")
            appendLine("روند ۷ روزه ویزیت")
            weeklyTrend.forEach { (day, count) -> appendLine(JalaliCalendar.fromGregorian(day) + ": " + count) }
            appendLine("")
            appendLine("وضعیت همکاری مشتریان")
            cooperationCounts.forEach { (status, count) -> appendLine(status + ": " + count) }
            appendLine("")
            appendLine("عملکرد محدوده‌ها")
            regionCounts.forEach { (region, count) -> appendLine(region + ": " + count + " ویزیت") }
            appendLine("")
            appendLine("فعالیت‌های اخیر")
            recentActivity.forEach { (date, type, title) -> appendLine(date + " • " + type + " • " + title) }
        }
    }

    Column(Modifier.fillMaxSize()) {
        NativeSpecializedWorkflowNavigator("taj.reports", workflow, store, userId, onOpenRelated)
        Text("گزارش‌های مدیریتی TAJ", style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Bold)
        Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-16", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
            Column(Modifier.padding(10.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                Text("فیلتر تاریخ شمسی و محدوده", fontWeight = FontWeight.SemiBold)
                OutlinedTextField(fromDateText, { fromDateText = it; filterError = "" }, label = { Text("از تاریخ شمسی") }, placeholder = { Text("۱۴۰۵/۱۰/۰۱") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                OutlinedTextField(toDateText, { toDateText = it; filterError = "" }, label = { Text("تا تاریخ شمسی") }, placeholder = { Text("۱۴۰۵/۱۰/۳۰") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                Box {
                    OutlinedButton(onClick = { territoryMenu = true }, modifier = Modifier.fillMaxWidth()) {
                        Text(if (territoryFilter == "all") "همه محدوده‌ها" else territoryFilter)
                    }
                    DropdownMenu(expanded = territoryMenu, onDismissRequest = { territoryMenu = false }) {
                        DropdownMenuItem(text = { Text("همه محدوده‌ها") }, onClick = { territoryFilter = "all"; territoryMenu = false })
                        territoryNames.forEach { region ->
                            DropdownMenuItem(text = { Text(region) }, onClick = { territoryFilter = region; territoryMenu = false })
                        }
                    }
                }
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-110", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-52", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { fromDateText = ""; toDateText = ""; territoryFilter = "all"; filterError = "" }) { Text("پاک‌کردن فیلتر") }
                    Text("تغییر فیلترها بلافاصله اعمال می‌شود.", style = MaterialTheme.typography.labelSmall)
                }
                if (!rangeValid) Text("تاریخ شمسی را بررسی کن؛ تاریخ شروع نباید بعد از تاریخ پایان باشد.", color = MaterialTheme.colorScheme.error)
                if (filterError.isNotBlank()) Text(filterError, color = MaterialTheme.colorScheme.error)
            }
        }
        if (tableErrors.isNotEmpty()) Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-17", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
            Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                Text("بارگذاری بخشی از اطلاعات ناموفق بود", color = MaterialTheme.colorScheme.error, fontWeight = FontWeight.SemiBold)
                tableErrors.forEach { (table, message) -> Text(table + ": " + message, style = MaterialTheme.typography.bodySmall) }
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-111", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-53", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = onRefresh) { Text("بارگذاری دوباره اطلاعات") }
            }
        }
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
            Text("خروجی PDF بر اساس فیلتر فعلی", style = MaterialTheme.typography.bodySmall)
            TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-112", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-54", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                pendingPdfText = reportText
                exportMessage = ""
                val fileDate = JalaliCalendar.fromGregorian(todayTehran).replace('/', '-')
                createPdfLauncher.launch("TAJ-Report-" + fileDate + ".pdf")
            }) { Text("ذخیره PDF") }
        }
        if (exportMessage.isNotBlank()) Text(exportMessage, style = MaterialTheme.typography.bodySmall)
        LazyColumn(Modifier.weight(1f).fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            item {
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    SummaryCard("مشتریان", cafes.length().toString(), Modifier.weight(1f))
                    SummaryCard("ویزیت در فیلتر", filteredReports.size.toString(), Modifier.weight(1f))
                }
            }
            item {
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    SummaryCard("فاکتور در فیلتر", filteredInvoices.size.toString(), Modifier.weight(1f))
                    SummaryCard("پیگیری باز", openFollowups.toString(), Modifier.weight(1f))
                    SummaryCard("مأموریت در فیلتر", filteredMissions.size.toString(), Modifier.weight(1f))
                }
            }
            item {
                Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-18", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                    Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(5.dp)) {
                        Text("وضعیت پیگیری‌ها", fontWeight = FontWeight.SemiBold)
                        Text("باز: " + openFollowups)
                        Text("عقب‌افتاده: " + overdueFollowups)
                        Text("کل پیگیری‌های در بازه: " + filteredFollowups.size)
                    }
                }
            }
            item {
                Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-19", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                    Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(5.dp)) {
                        Text("روند ۷ روزه ویزیت", fontWeight = FontWeight.SemiBold)
                        weeklyTrend.forEach { (day, count) ->
                            Text(JalaliCalendar.fromGregorian(day) + " • " + count + " ویزیت")
                        }
                    }
                }
            }
            item {
                Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-20", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                    Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(5.dp)) {
                        Text("وضعیت همکاری مشتریان", fontWeight = FontWeight.SemiBold)
                        Text("فعال: " + (cooperationCounts["active"] ?: 0))
                        Text("نزدیک خرید: " + (cooperationCounts["near_purchase"] ?: 0))
                        Text("در مذاکره: " + (cooperationCounts["negotiation"] ?: 0))
                        Text("متوقف موقت: " + (cooperationCounts["temporarily_paused"] ?: 0))
                        Text("ناموفق: " + (cooperationCounts["unsuccessful"] ?: 0))
                    }
                }
            }
            item {
                Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-21", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                    Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(5.dp)) {
                        Text("فروش به تفکیک ارز", fontWeight = FontWeight.SemiBold)
                        if (revenueByCurrency.isEmpty()) Text("فاکتور قطعی در این فیلتر وجود ندارد.")
                        revenueByCurrency.forEach { (currency, amount) -> Text(currency + ": " + amount.toPlainString()) }
                    }
                }
            }
            item {
                Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-22", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                    Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(5.dp)) {
                        Text("عملکرد محدوده‌ها", fontWeight = FontWeight.SemiBold)
                        if (regionCounts.isEmpty()) Text("گزارش ویزیتی در این محدوده/بازه وجود ندارد.")
                        regionCounts.forEach { (region, count) -> Text(region + " • " + count + " ویزیت") }
                    }
                }
            }
            item {
                Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-23", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                    Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(5.dp)) {
                        Text("فعالیت‌های اخیر", fontWeight = FontWeight.SemiBold)
                        if (recentActivity.isEmpty()) Text("فعالیتی در این فیلتر وجود ندارد.")
                        recentActivity.forEach { (date, type, title) -> Text(date + " • " + type + " • " + title) }
                    }
                }
            }
        }
    }
}

private fun buildTajReportPdf(text: String): PdfDocument {
    val pdf = PdfDocument()
    val pageWidth = 595
    val pageHeight = 842
    val margin = 42f
    val contentWidth = pageWidth - margin.toInt() * 2
    val bodyPaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
        color = android.graphics.Color.rgb(25, 30, 34)
        textSize = 11f
        typeface = Typeface.create("sans-serif", Typeface.NORMAL)
    }
    val layout = StaticLayout.Builder.obtain(text, 0, text.length, bodyPaint, contentWidth)
        .setAlignment(Layout.Alignment.ALIGN_NORMAL)
        .setTextDirection(TextDirectionHeuristics.RTL)
        .setLineSpacing(3f, 1f)
        .setIncludePad(true)
        .build()
    val top = 48f
    val bottom = 792f
    val availableHeight = (bottom - top).toInt()
    var startLine = 0
    var pageNumber = 1
    while (startLine < layout.lineCount) {
        val startY = layout.getLineTop(startLine)
        var endLine = layout.getLineForVertical(startY + availableHeight)
        if (endLine <= startLine) endLine = (startLine + 1).coerceAtMost(layout.lineCount)
        if (endLine > layout.lineCount) endLine = layout.lineCount
        val endY = if (endLine < layout.lineCount) layout.getLineTop(endLine) else layout.height
        val page = pdf.startPage(PdfDocument.PageInfo.Builder(pageWidth, pageHeight, pageNumber).create())
        val canvas = page.canvas
        canvas.drawColor(android.graphics.Color.WHITE)
        val headerPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = android.graphics.Color.rgb(0, 130, 155)
            textSize = 12f
            typeface = Typeface.create("sans-serif-medium", Typeface.NORMAL)
            textAlign = Paint.Align.RIGHT
        }
        canvas.drawText("ALFA DRAGON • TAJ", pageWidth - margin, 28f, headerPaint)
        canvas.save()
        canvas.translate(margin, top - startY)
        canvas.clipRect(0f, startY.toFloat(), contentWidth.toFloat(), endY.toFloat())
        layout.draw(canvas)
        canvas.restore()
        val footerPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = android.graphics.Color.DKGRAY
            textSize = 9f
            textAlign = Paint.Align.CENTER
        }
        canvas.drawText("صفحه $pageNumber", pageWidth / 2f, 820f, footerPaint)
        pdf.finishPage(page)
        startLine = endLine
        pageNumber++
    }
    if (pageNumber == 1) {
        val page = pdf.startPage(PdfDocument.PageInfo.Builder(pageWidth, pageHeight, 1).create())
        page.canvas.drawColor(android.graphics.Color.WHITE)
        pdf.finishPage(page)
    }
    return pdf
}


@Composable
private fun SummaryCard(title: String, value: String, modifier: Modifier = Modifier) {
    Card(modifier) {
        Column(Modifier.padding(14.dp)) {
            Text(title, style = MaterialTheme.typography.bodySmall)
            Text(value, style = MaterialTheme.typography.headlineSmall, fontWeight = FontWeight.Bold)
        }
    }
}

@Composable
private fun ActionsNativeScreen(
    userId: String,
    store: SecureSessionStore,
    api: ApiClient,
    workflow: JSONObject?,
    onOpenRelated: (String) -> Unit,
    canManageFollowups: Boolean,
    canManageMissions: Boolean,
    onRefresh: () -> Unit,
    cafes: JSONArray,
    contacts: JSONArray,
    followups: JSONArray,
    missions: JSONArray,
    stops: JSONArray,
    notifications: JSONArray,
    followupReminders: JSONArray,
    highlightRecordId: String?,
    onOpenMission: (String) -> Unit
) {
    val cafeRows = (0 until cafes.length()).mapNotNull { cafes.optJSONObject(it) }
    val contactRows = (0 until contacts.length()).mapNotNull { contacts.optJSONObject(it) }
    val followupRows = (0 until followups.length()).mapNotNull { followups.optJSONObject(it) }
    val missionRows = (0 until missions.length()).mapNotNull { missions.optJSONObject(it) }
    val stopRows = (0 until stops.length()).mapNotNull { stops.optJSONObject(it) }
    var selectedFollowup by remember(userId) { mutableStateOf<JSONObject?>(null) }
    var selectedFollowupOutcome by remember(userId) { mutableStateOf("success") }
    var selectedMissionForReport by remember(userId) { mutableStateOf<JSONObject?>(null) }
    var selectedMissionOutcome by remember(userId) { mutableStateOf("success") }
    var clockTick by remember { mutableStateOf(System.currentTimeMillis()) }
    LaunchedEffect(Unit) {
        while (true) {
            delay(1_000)
            clockTick = System.currentTimeMillis()
        }
    }
    Column(Modifier.fillMaxSize()) {
        NativeSpecializedWorkflowNavigator("taj.actions", workflow, store, userId, onOpenRelated)
        Text("مرکز اعلان‌ها و یادآوری‌ها", style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Bold)
        Text("پیگیری‌ها: ${followups.length()} • مأموریت‌ها: ${missions.length()} • اعلان‌ها: ${notifications.length()}", style = MaterialTheme.typography.bodySmall)
        if (clockTick > 0L) Text("موعد پیگیری‌ها به‌صورت لحظه‌ای بررسی می‌شود", style = MaterialTheme.typography.labelSmall)
        LazyColumn(verticalArrangement = Arrangement.spacedBy(8.dp)) {
            item { Text("اعلان‌ها و یادآوری‌های مأموریت", fontWeight = FontWeight.SemiBold) }
            items((0 until notifications.length()).mapNotNull { notifications.optJSONObject(it) }.sortedByDescending { it.optString("scheduled_at") }) { notification ->
                val missionId = notification.optString("record_id")
                val mission = missionRows.firstOrNull { it.optString("id") == missionId }
                val relatedStopCafeIds = stopRows.filter {
                    it.optString("mission_id") == missionId || it.optString("operation_id") == missionId
                }.map { it.optString("cafe_id") }
                val cafeId = mission?.let { current -> missionCustomerId(current, followupRows) }.orEmpty()
                val notificationCustomerIds = (listOf(cafeId) + relatedStopCafeIds).filter { it.isNotBlank() }.distinct()
                val notificationCustomerRows = notificationCustomerIds.mapNotNull { id -> cafeRows.firstOrNull { it.optString("id") == id } }
                Card(Modifier.fillMaxWidth().clickable { if (mission != null) onOpenMission(missionId) }) {
                    Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(3.dp)) {
                        Text(notification.optString("title", "اعلان TAJ"), fontWeight = FontWeight.Bold)
                        Text(notification.optString("body", ""))
                        if (mission != null) {
                            if (notificationCustomerRows.isEmpty()) {
                                Text(mission.optString("title"), fontWeight = FontWeight.SemiBold)
                            } else {
                                notificationCustomerRows.forEach { customer ->
                                    val manager = contactRows.firstOrNull {
                                        it.optString("cafe_id") == customer.optString("id") && it.optBoolean("is_primary")
                                    } ?: contactRows.firstOrNull { it.optString("cafe_id") == customer.optString("id") }
                                    val area = customer.optString("area").ifBlank { customer.optString("neighborhood") }
                                    val lines = customer.optString("coffee_lines").ifBlank { customer.optString("consumption_line") }.ifBlank { customer.optString("product_lines") }
                                    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                        NativeDeviceProfileImage(userId, "customer", customer.optString("id"), 0)
                                        Column(Modifier.weight(1f)) {
                                            Text(customer.optString("name"), fontWeight = FontWeight.SemiBold)
                                            Text("مدیر: ${manager?.optString("full_name").orEmpty().ifBlank { "ثبت نشده" }} • تماس: ${manager?.optString("phone").orEmpty().ifBlank { customer.optString("phone").ifBlank { "ثبت نشده" } }}", style = MaterialTheme.typography.bodySmall)
                                            Text("محدوده: ${area.ifBlank { "ثبت نشده" }} • لاین: ${lines.ifBlank { "ثبت نشده" }}", style = MaterialTheme.typography.bodySmall)
                                        }
                                    }
                                }
                            }
                            Text("ثبت مأموریت: ${formatJalaliDate(mission.optString("created_at"))} • موعد: ${formatJalaliDate(mission.optString("deadline_at"))}", style = MaterialTheme.typography.labelSmall)
                            Text("توضیحات: ${mission.optString("description").ifBlank { "—" }}", style = MaterialTheme.typography.bodySmall)
                            TextButton(onClick = { onOpenMission(missionId) }, modifier = Modifier.align(Alignment.CenterHorizontally)) { Text("مشاهده گزارش دقیق مأموریت") }
                            val missionDue = missionIsDue(mission.optString("deadline_at"))
                            val missionFinal = mission.optString("status") in setOf("completed", "cancelled", "closed")
                            if (canManageMissions && missionDue && !missionFinal) {
                                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End) {
                                    Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-114", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), 
                                        onClick = {
                                            selectedMissionForReport = mission
                                            selectedMissionOutcome = "success"
                                            store.setLastNativeDialog(userId, "taj.missions", "complete_success")
                                            store.setLastNativeDialogPayload(userId, "taj.missions", missionId)
                                        },
                                        colors = androidx.compose.material3.ButtonDefaults.buttonColors(containerColor = Color(0xFF159447))
                                    ) { Text("انجام شد") }
                                    Spacer(Modifier.size(6.dp))
                                    Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-115", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), 
                                        onClick = {
                                            selectedMissionForReport = mission
                                            selectedMissionOutcome = "failure"
                                            store.setLastNativeDialog(userId, "taj.missions", "complete_failure")
                                            store.setLastNativeDialogPayload(userId, "taj.missions", missionId)
                                        },
                                        colors = androidx.compose.material3.ButtonDefaults.buttonColors(containerColor = Color(0xFFC62828))
                                    ) { Text("انجام نشد") }
                                }
                            }
                            if (canManageMissions && store.hasNativeDraft(userId, "mission-completion:$missionId:") && !missionFinal) {
                                TextButton(onClick = {
                                    selectedMissionForReport = mission
                                    selectedMissionOutcome = store.nativeDraft(userId, "mission-completion:$missionId:outcome") ?: "success"
                                    store.setLastNativeDialog(userId, "taj.missions", "complete_${selectedMissionOutcome}")
                                    store.setLastNativeDialogPayload(userId, "taj.missions", missionId)
                                }, modifier = Modifier.fillMaxWidth()) { Text("ادامه پیش‌نویس گزارش مأموریت") }
                            }
                        }
                        Text("زمان اعلان: ${formatJalaliDate(notification.optString("scheduled_at"))} • ${when (notification.optString("notification_type")) { "success" -> "موفقیت"; "reminder" -> "یادآوری"; "warning" -> "هشدار"; else -> "اعلان" }}", style = MaterialTheme.typography.labelSmall)
                    }
                }
            }
            item { Text("یادآوری‌های زمان‌بندی‌شده پیگیری", fontWeight = FontWeight.SemiBold) }
            items((0 until followupReminders.length()).mapNotNull { followupReminders.optJSONObject(it) }
                .filter { reminder ->
                    followupRows.firstOrNull { it.optString("id") == reminder.optString("followup_id").ifBlank { reminder.optString("record_id") } }
                        ?.optString("status") !in setOf("done", "completed", "cancelled", "closed")
                }.sortedBy { reminder -> reminder.optString("scheduled_for").ifBlank { reminder.optString("scheduled_at") } }) { reminder ->
                val followup = followupRows.firstOrNull { it.optString("id") == reminder.optString("followup_id").ifBlank { reminder.optString("record_id") } }
                val cafe = cafeRows.firstOrNull { it.optString("id") == followup?.optString("cafe_id") }
                val manager = contactRows.firstOrNull { it.optString("cafe_id") == cafe?.optString("id") && it.optBoolean("is_primary") }
                    ?: contactRows.firstOrNull { it.optString("cafe_id") == cafe?.optString("id") }
                Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-24", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                    Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(3.dp)) {
                        Text(reminder.optJSONObject("payload")?.optString("title").orEmpty().ifBlank { followup?.optString("title").orEmpty().ifBlank { "یادآوری پیگیری مشتری" } }, fontWeight = FontWeight.SemiBold)
                        if (cafe != null) {
                            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                NativeDeviceProfileImage(userId, "customer", cafe.optString("id"), 0)
                                Column(Modifier.weight(1f)) {
                                    Text(cafe.optString("name"), fontWeight = FontWeight.SemiBold)
                                    Text("مدیر: ${manager?.optString("full_name").orEmpty().ifBlank { "ثبت نشده" }} • تماس: ${manager?.optString("phone").orEmpty().ifBlank { "ثبت نشده" }}", style = MaterialTheme.typography.bodySmall)
                                    Text("محدوده: ${cafe.optString("area").ifBlank { cafe.optString("neighborhood") }} • لاین/نیاز: ${cafe.optString("needs_summary")}", style = MaterialTheme.typography.bodySmall)
                                }
                            }
                        }
                        Text(followup?.optString("details").orEmpty().ifBlank { reminder.optJSONObject("payload")?.toString(2).orEmpty() }, style = MaterialTheme.typography.bodySmall)
                        Text("موعد یادآوری: ${formatJalaliDate(reminder.optString("scheduled_for").ifBlank { reminder.optString("scheduled_at") })}", style = MaterialTheme.typography.labelSmall)
                    }
                }
            }
            item { Text("پیگیری‌های مشتریان", fontWeight = FontWeight.SemiBold) }
            items(followupRows) { followup ->
                val followupId = followup.optString("id")
                val cafe = cafeRows.firstOrNull { it.optString("id") == followup.optString("cafe_id") }
                val manager = contactRows.firstOrNull { it.optString("cafe_id") == cafe?.optString("id") && it.optBoolean("is_primary") }
                    ?: contactRows.firstOrNull { it.optString("cafe_id") == cafe?.optString("id") }
                val due = missionIsDue(followup.optString("due_at"))
                val followupStatusLabel = when (followup.optString("status")) {
                    "done", "completed" -> "تکمیل‌شده"
                    "cancelled", "closed" -> "لغوشده"
                    else -> "باز"
                }
                val isFinal = followup.optString("status") in setOf("done", "completed", "cancelled", "closed")
                Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-25", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                    Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(5.dp)) {
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(3.dp)) {
                                Text(followup.optString("title").ifBlank { "پیگیری • ${cafe?.optString("name") ?: "مشتری"}" }, fontWeight = FontWeight.SemiBold)
                                if (cafe != null) {
                                    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                        NativeDeviceProfileImage(userId, "customer", cafe.optString("id"), 0)
                                        Column(Modifier.weight(1f)) {
                                            Text(cafe.optString("name"), fontWeight = FontWeight.SemiBold)
                                            Text("مدیر: ${manager?.optString("full_name").orEmpty().ifBlank { "ثبت نشده" }} • تماس: ${manager?.optString("phone").orEmpty().ifBlank { "ثبت نشده" }}", style = MaterialTheme.typography.bodySmall)
                                            Text("محدوده: ${cafe.optString("area").ifBlank { cafe.optString("neighborhood") }} • لاین/نیاز: ${cafe.optString("needs_summary")}", style = MaterialTheme.typography.bodySmall)
                                        }
                                    }
                                }
                                if (followupId == highlightRecordId) Text("از اعلان باز شده", color = MaterialTheme.colorScheme.primary, style = MaterialTheme.typography.labelSmall)
                                Text(followup.optString("details").ifBlank { followup.optString("notes") }, style = MaterialTheme.typography.bodySmall)
                                Text("موعد: ${formatJalaliDate(followup.optString("due_at"))} • وضعیت: $followupStatusLabel", style = MaterialTheme.typography.labelSmall)
                            }
                            if (canManageFollowups && due && !isFinal) {
                                Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(6.dp)) {
                                    Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-117", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), 
                                        onClick = {
                                            selectedFollowup = followup
                                            selectedFollowupOutcome = "success"
                                            store.setLastNativeDialog(userId, "taj.actions", "followup_success")
                                            store.setLastNativeDialogPayload(userId, "taj.actions", followupId)
                                        },
                                        colors = androidx.compose.material3.ButtonDefaults.buttonColors(containerColor = Color(0xFF159447))
                                    ) { Text("انجام شد") }
                                    Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-118", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), 
                                        onClick = {
                                            selectedFollowup = followup
                                            selectedFollowupOutcome = "failure"
                                            store.setLastNativeDialog(userId, "taj.actions", "followup_failure")
                                            store.setLastNativeDialogPayload(userId, "taj.actions", followupId)
                                        },
                                        colors = androidx.compose.material3.ButtonDefaults.buttonColors(containerColor = Color(0xFFC62828))
                                    ) { Text("انجام نشد") }
                                }
                            }
                        }
                        if (canManageFollowups && store.hasNativeDraft(userId, "followup-outcome:$followupId:") && !isFinal) {
                            TextButton(onClick = {
                                selectedFollowup = followup
                                selectedFollowupOutcome = store.nativeDraft(userId, "followup-outcome:$followupId:outcome") ?: "success"
                                store.setLastNativeDialog(userId, "taj.actions", "followup_${selectedFollowupOutcome}")
                                store.setLastNativeDialogPayload(userId, "taj.actions", followupId)
                            }, modifier = Modifier.fillMaxWidth()) { Text("ادامه پیش‌نویس گزارش پیگیری") }
                        }
                    }
                }
            }
        }
    }
    selectedFollowup?.let { followup ->
        FollowupOutcomeDialog(
            followup = followup,
            store = store,
            userId = userId,
            api = api,
            outcome = selectedFollowupOutcome,
            onDismiss = {
                selectedFollowup = null
                store.setLastNativeDialog(userId, "taj.actions", null)
                store.setLastNativeDialogPayload(userId, "taj.actions", null)
            },
            onSaved = {
                selectedFollowup = null
                store.setLastNativeDialog(userId, "taj.actions", null)
                store.setLastNativeDialogPayload(userId, "taj.actions", null)
                store.clearNativeDrafts(userId, "followup-outcome:${followup.optString("id")}:")
                onRefresh()
            }
        )
    }
    selectedMissionForReport?.let { mission ->
        MissionCompletionDialog(
            mission = mission, store = store, userId = userId, api = api, outcome = selectedMissionOutcome,
            onDismiss = {
                selectedMissionForReport = null
                store.setLastNativeDialog(userId, "taj.missions", null)
                store.setLastNativeDialogPayload(userId, "taj.missions", null)
            },
            onSaved = {
                selectedMissionForReport = null
                store.setLastNativeDialog(userId, "taj.missions", null)
                store.setLastNativeDialogPayload(userId, "taj.missions", null)
                store.clearNativeDrafts(userId, "mission-completion:${mission.optString("id")}:")
                onRefresh()
            }
        )
    }
}

@Composable
private fun FollowupOutcomeDialog(
    followup: JSONObject,
    store: SecureSessionStore,
    userId: String,
    api: ApiClient,
    outcome: String,
    onDismiss: () -> Unit,
    onSaved: () -> Unit
) {
    val scope = rememberCoroutineScope()
    val formKey = "followup-outcome:${followup.optString("id")}"
    var report by rememberNativeDraftText(store, userId, formKey, "report", "")
    var savedOutcome by rememberNativeDraftText(store, userId, formKey, "outcome", outcome)
    LaunchedEffect(outcome) { savedOutcome = outcome }
    var preview by remember { mutableStateOf(false) }
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    val success = outcome == "success"
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { NativeDialogTitle(if (success) "ثبت انجام پیگیری" else "ثبت عدم اجرا و ارجاع پیگیری", onDismiss) },
        text = {
            Column {
                Text(followup.optString("title", "پیگیری مشتری"))
                Text(if (success) "گزارش انجام واقعی پیگیری را ثبت کن." else "علت عدم اجرا و اقدام بعدی را ثبت کن؛ پیگیری باز می‌ماند.")
                OutlinedTextField(
                    report, { report = it; preview = false },
                    label = { Text(if (success) "گزارش انجام پیگیری" else "علت عدم اجرا و گزارش ارجاع") },
                    modifier = Modifier.fillMaxWidth(), minLines = 3
                )
                if (preview) Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-26", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                    Column(Modifier.padding(10.dp)) {
                        Text("پیش‌نمایش گزارش", fontWeight = FontWeight.Bold)
                        Text(if (success) "نتیجه: انجام شد" else "نتیجه: انجام نشد / پیگیری باز می‌ماند")
                        Text(report)
                    }
                }
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        },
        confirmButton = {
            if (!preview) Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-120", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { preview = true }, enabled = report.trim().length >= 3) { Text("پیش‌نمایش") }
            else Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-121", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), 
                enabled = !busy && report.trim().length >= 3,
                colors = androidx.compose.material3.ButtonDefaults.buttonColors(containerColor = if (success) Color(0xFF159447) else Color(0xFFC62828)),
                onClick = {
                    busy = true
                    scope.launch {
                        try {
                            val followupId = followup.optString("id")
                            api.rpc(
                                "taj_crm_record_followup_outcome",
                                JSONObject().put("p_followup_id", followupId).put("p_outcome", outcome)
                                    .put("p_report_text", report.trim()).put("p_confirm", true)
                            )
                            val verified = api.read("taj.actions", "customer_followups", 1, JSONObject().put("id", followupId))
                                .optJSONObject(0)
                            val expected = if (success) "done" else "open"
                            if (verified == null || verified.optString("status") != expected ||
                                !verified.optString("details").contains(report.trim())) {
                                throw IllegalStateException("بازخوانی مستقل گزارش پیگیری تأیید نشد.")
                            }
                            val events = api.read("taj.actions", "operation_events", 5, JSONObject().put("entity_id", followupId))
                            if ((0 until events.length()).mapNotNull { events.optJSONObject(it) }
                                    .none { it.optString("event_type") in setOf("customer_followup_completed", "customer_followup_non_execution_report") }) {
                                throw IllegalStateException("رویداد ممیزی گزارش پیگیری تأیید نشد.")
                            }
                            onSaved()
                        } catch (e: Exception) {
                            error = e.message ?: "ثبت گزارش پیگیری ناموفق بود."
                        } finally {
                            busy = false
                        }
                    }
                }
            ) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی گزارش") }
        },
        dismissButton = { TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-122", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-58", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = onDismiss) { Text("انصراف") } }
    )
}

@Composable
private fun NativeDataScreen(moduleKey: String, tables: Map<String, JSONArray>) {
    Column(Modifier.fillMaxSize()) {
        Text(moduleTitle(moduleKey), style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Bold)
        LazyColumn(verticalArrangement = Arrangement.spacedBy(8.dp)) {
            items(tables.keys.toList()) { table ->
                val rows = tables[table] ?: JSONArray()
                Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-27", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                    Column(Modifier.padding(12.dp)) {
                        Text(table, fontWeight = FontWeight.SemiBold)
                        Text("${rows.length()} رکورد قابل مشاهده", style = MaterialTheme.typography.bodySmall)
                        for (index in 0 until minOf(rows.length(), 5)) {
                            val row = rows.optJSONObject(index) ?: continue
                            Text(row.optString("title").ifBlank { row.optString("name").ifBlank { row.optString("id") } }, modifier = Modifier.padding(top = 5.dp))
                        }
                    }
                }
            }
        }
    }
}

@Composable
internal fun VisitReportDialog(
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
    onSaved: () -> Unit,
    onPrepared: ((JSONObject) -> Unit)? = null,
    sharedTerritory: JSONObject? = null,
    sharedTerritoryId: String? = null
) {
    val scope = rememberCoroutineScope()
    val formKey = "visit:" + (existingCafe?.optString("id")?.takeIf { it.isNotBlank() } ?: "new")
    var matchedCafe by remember { mutableStateOf(existingCafe) }
    var name by rememberNativeDraftText(store, userId, formKey, "customer_name", existingCafe?.optString("name").orEmpty())
    var phone by rememberNativeDraftText(store, userId, formKey, "customer_phone", existingCafe?.optString("phone").orEmpty())
    var address by rememberNativeDraftText(store, userId, formKey, "customer_address", existingCafe?.optString("address").orEmpty())
    var area by rememberNativeDraftText(store, userId, formKey, "area", sharedTerritory?.optString("name") ?: existingCafe?.optString("neighborhood").orEmpty())
    val initialTerritory = sharedTerritory ?: (0 until territories.length()).mapNotNull { territories.optJSONObject(it) }.firstOrNull {
        (existingCafe?.optString("territory_id")?.takeIf { id -> id.isNotBlank() } == it.optString("id")) ||
            normalizeArea(it.optString("name")) == normalizeArea(area)
    }
    fun territoryForNeighborhood(name: String, neighborhoodId: String? = null): JSONObject? {
        val mappedTerritoryId = neighborhoodId?.let { id ->
            (0 until territoryNeighborhoods.length()).mapNotNull { territoryNeighborhoods.optJSONObject(it) }
                .firstOrNull { it.optString("neighborhood_id") == id }?.optString("territory_id")
        }
        val territoryRows = (0 until territories.length()).mapNotNull { territories.optJSONObject(it) }
        return territoryRows.firstOrNull { mappedTerritoryId != null && it.optString("id") == mappedTerritoryId }
            ?: territoryRows.firstOrNull { normalizeArea(it.optString("name")) == normalizeArea(name) }
    }
    var selectedTerritoryId by rememberNativeDraftNullableText(store, userId, formKey, "territory_id", sharedTerritoryId ?: initialTerritory?.optString("id"))
    var selectedNeighborhoodName by rememberNativeDraftText(store, userId, formKey, "selected_neighborhood", if (sharedTerritory != null) sharedTerritory.optString("name") else if (initialTerritory != null) existingCafe?.optString("neighborhood").orEmpty() else "")
    var neighborhoodResults by remember { mutableStateOf(JSONArray()) }
    var neighborhoodMenu by remember { mutableStateOf(false) }
    var north by rememberNativeDraftText(store, userId, formKey, "north", initialTerritory?.optString("north_boundary").orEmpty())
    var south by rememberNativeDraftText(store, userId, formKey, "south", initialTerritory?.optString("south_boundary").orEmpty())
    var east by rememberNativeDraftText(store, userId, formKey, "east", initialTerritory?.optString("east_boundary").orEmpty())
    var west by rememberNativeDraftText(store, userId, formKey, "west", initialTerritory?.optString("west_boundary").orEmpty())
    val cafeContacts = (0 until contacts.length()).mapNotNull { contacts.optJSONObject(it) }
        .filter { matchedCafe != null && it.optString("cafe_id") == matchedCafe?.optString("id") }
    val existingContact = cafeContacts.firstOrNull { it.optBoolean("is_primary", false) } ?: cafeContacts.firstOrNull()
    var addNewContact by rememberNativeDraftBoolean(store, userId, formKey, "add_new_contact", existingCafe == null || existingContact == null)
    var selectedContactId by rememberNativeDraftNullableText(store, userId, formKey, "contact_id", existingContact?.optString("id"))
    var contactName by rememberNativeDraftText(store, userId, formKey, "contact_name", if (existingContact != null) existingContact.optString("full_name") else "")
    var contactPhone by rememberNativeDraftText(store, userId, formKey, "contact_phone", if (existingContact != null) existingContact.optString("phone") else "")
    var consumption by rememberNativeDraftText(store, userId, formKey, "consumption", existingCafe?.optString("monthly_consumption_kg").orEmpty())
    var supplier by rememberNativeDraftText(store, userId, formKey, "supplier", existingCafe?.optString("current_supplier").orEmpty())
    var needs by rememberNativeDraftText(store, userId, formKey, "needs", existingCafe?.optString("needs_summary").orEmpty())
    var report by rememberNativeDraftText(store, userId, formKey, "report", "")
    var conversionProbability by rememberNativeDraftText(store, userId, formKey, "conversion_probability", "")
    var conversionProbabilityMenu by remember { mutableStateOf(false) }
    var cooperationStatus by rememberNativeDraftText(store, userId, formKey, "cooperation_status", existingCafe?.optString("cooperation_status")?.takeIf { it in setOf("active","near_purchase","negotiation","temporarily_paused","unsuccessful") } ?: "active")
    val previousGrade = (0 until reports.length()).mapNotNull { reports.optJSONObject(it) }
        .filter { existingCafe != null && it.optString("cafe_id") == existingCafe.optString("id") }
        .maxByOrNull { it.optString("visit_date") }?.optString("cafe_grade_snapshot").orEmpty()
    var cafeGrade by rememberNativeDraftText(store, userId, formKey, "cafe_grade", previousGrade)
    var noCooperationDelay by rememberNativeDraftText(store, userId, formKey, "followup_delay", "30")
    var followupDate by rememberNativeDraftText(store, userId, formKey, "followup_date", "")
    var followupRegistered by rememberNativeDraftBoolean(store, userId, formKey, "followup_registered", false)
    var followupDetails by rememberNativeDraftText(store, userId, formKey, "followup_details", "")
    var statusMenu by remember { mutableStateOf(false) }
    var gradeMenu by remember { mutableStateOf(false) }
    var delayMenu by remember { mutableStateOf(false) }
    var createProfile by rememberNativeDraftBoolean(store, userId, formKey, "create_profile", existingCafe == null)
    var identityCandidates by remember { mutableStateOf(emptyList<JSONObject>()) }
    var selectedIdentityIndex by remember { mutableStateOf(0) }
    var showIdentityConfirmation by remember { mutableStateOf(false) }
    var identityNeedsDecision by remember { mutableStateOf(false) }
    var rejectedIdentityQuery by remember { mutableStateOf("") }
    var preview by remember { mutableStateOf(false) }
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    val previewVisitDate = remember { JalaliCalendar.fromGregorian(LocalDate.now(ZoneId.of("Asia/Tehran"))) }

    fun normalizeCafeIdentity(value: String): String =
        normalizeArea(value).replace(Regex("[\\p{Punct}،؛؟!…ـ]"), "").replace(Regex("\\s+"), "")

    fun cafeNameMatches(query: String, candidate: String): Boolean {
        val left = normalizeCafeIdentity(query)
        val right = normalizeCafeIdentity(candidate)
        if (left.length < 3 || right.isBlank()) return false
        if (left == right) return true
        if (left.length > right.length + 1 || right.length > left.length + 1) return false
        var i = 0
        var j = 0
        var edits = 0
        while (i < left.length && j < right.length) {
            if (left[i] == right[j]) { i++; j++; continue }
            edits++
            if (edits > 1) return false
            if (left.length > right.length) i++
            else if (right.length > left.length) j++
            else { i++; j++ }
        }
        if (i < left.length || j < right.length) edits++
        return edits <= 1
    }

    LaunchedEffect(name) {
        if (existingCafe != null) return@LaunchedEffect
        val query = normalizeCafeIdentity(name)
        if (query.length < 3) {
            identityNeedsDecision = false
            return@LaunchedEffect
        }
        delay(450)
        if (normalizeCafeIdentity(name) != query || rejectedIdentityQuery == query) return@LaunchedEffect
        val matches = (0 until cafes.length()).mapNotNull { cafes.optJSONObject(it) }
            .filter { it.optString("organization_id") == organizationId && cafeNameMatches(name, it.optString("name")) }
            .distinctBy { it.optString("id") }
            .take(12)
        if (matches.isNotEmpty() && matchedCafe?.optString("id") !in matches.map { it.optString("id") }) {
            identityCandidates = matches
            selectedIdentityIndex = 0
            identityNeedsDecision = true
            showIdentityConfirmation = true
            preview = false
        } else if (matches.isEmpty()) {
            matchedCafe = null
            createProfile = true
            identityNeedsDecision = false
        }
    }

    LaunchedEffect(area) {
        if (area.length < 2 || area == selectedNeighborhoodName) {
            neighborhoodResults = JSONArray()
            neighborhoodMenu = false
        } else {
            delay(250)
            runCatching {
                val result = api.function(JSONObject().put("action", "neighborhood_search").put("module_key", "taj.crm").put("query", area).put("limit", 8))
                neighborhoodResults = result.optJSONArray("results") ?: JSONArray()
                val exact = (0 until neighborhoodResults.length()).mapNotNull { neighborhoodResults.optJSONObject(it) }
                    .firstOrNull { normalizeArea(it.optString("canonical_name")) == normalizeArea(area) }
                if (exact != null) {
                    selectedNeighborhoodName = exact.optString("canonical_name")
                    val match = territoryForNeighborhood(exact.optString("canonical_name"), exact.optString("id"))
                    selectedTerritoryId = match?.optString("id")
                    if (match != null) {
                        north = match.optString("north_boundary")
                        south = match.optString("south_boundary")
                        east = match.optString("east_boundary")
                        west = match.optString("west_boundary")
                    }
                    neighborhoodMenu = false
                } else {
                    neighborhoodMenu = neighborhoodResults.length() > 0
                }
            }.onFailure {
                neighborhoodResults = JSONArray()
                neighborhoodMenu = false
            }
        }
    }

    AlertDialog(
        onDismissRequest = onDismiss,
        title = { NativeDialogTitle(if (existingCafe == null) "ثبت گزارش ویزیت" else "گزارش برای ${existingCafe.optString("name")}", onDismiss) },
        text = {
            Column(Modifier.height(520.dp).verticalScroll(rememberScrollState())) {
                OutlinedTextField(
                    name,
                    {
                        name = it
                        preview = false
                        if (existingCafe == null && matchedCafe != null && normalizeCafeIdentity(it) != normalizeCafeIdentity(matchedCafe?.optString("name").orEmpty())) {
                            matchedCafe = null
                            selectedContactId = null
                            addNewContact = true
                            createProfile = true
                        }
                    },
                    label = { Text("نام کافه") },
                    modifier = Modifier.fillMaxWidth(),
                    enabled = existingCafe == null && matchedCafe == null
                )
                OutlinedTextField(phone, { phone = it; preview = false }, label = { Text("شماره موبایل") }, modifier = Modifier.fillMaxWidth(), enabled = matchedCafe == null)
                if (onPrepared == null) {
                    Box {
                        OutlinedTextField(area, {
                            val newArea = it
                            area = newArea
                            preview = false
                            selectedNeighborhoodName = ""
                            val match = territoryForNeighborhood(newArea)
                            selectedTerritoryId = match?.optString("id")
                            if (match != null) {
                                north = match.optString("north_boundary")
                                south = match.optString("south_boundary")
                                east = match.optString("east_boundary")
                                west = match.optString("west_boundary")
                            } else {
                                north = ""; south = ""; east = ""; west = ""
                            }
                        }, label = { Text("محدوده / محله (جست‌وجوی زنده)") }, modifier = Modifier.fillMaxWidth(), enabled = existingCafe == null && matchedCafe == null)
                        DropdownMenu(expanded = neighborhoodMenu, onDismissRequest = { neighborhoodMenu = false }) {
                            for (index in 0 until neighborhoodResults.length()) {
                                val item = neighborhoodResults.optJSONObject(index) ?: continue
                                DropdownMenuItem(text = { Text(item.optString("canonical_name")) }, onClick = {
                                    val canonical = item.optString("canonical_name")
                                    area = canonical
                                    selectedNeighborhoodName = canonical
                                    neighborhoodMenu = false
                                    preview = false
                                    val match = territoryForNeighborhood(canonical, item.optString("id"))
                                    selectedTerritoryId = match?.optString("id")
                                    if (match != null) {
                                        north = match.optString("north_boundary")
                                        south = match.optString("south_boundary")
                                        east = match.optString("east_boundary")
                                        west = match.optString("west_boundary")
                                    } else {
                                        north = ""; south = ""; east = ""; west = ""
                                    }
                                })
                            }
                        }
                    }
                }
                OutlinedTextField(address, { address = it; preview = false }, label = { Text("نشانی کافه") }, modifier = Modifier.fillMaxWidth(), enabled = matchedCafe == null)
                if (onPrepared == null) {
                    Text(if (selectedTerritoryId != null) "مرزهای محدوده ثبت‌شده" else "مرزهای محدوده جدید (دستی)", fontWeight = FontWeight.SemiBold, modifier = Modifier.padding(top = 8.dp))
                    OutlinedTextField(north, { north = it; preview = false }, label = { Text("شمال") }, modifier = Modifier.fillMaxWidth(), enabled = selectedTerritoryId == null)
                    OutlinedTextField(south, { south = it; preview = false }, label = { Text("جنوب") }, modifier = Modifier.fillMaxWidth(), enabled = selectedTerritoryId == null)
                    OutlinedTextField(east, { east = it; preview = false }, label = { Text("شرق") }, modifier = Modifier.fillMaxWidth(), enabled = selectedTerritoryId == null)
                    OutlinedTextField(west, { west = it; preview = false }, label = { Text("غرب") }, modifier = Modifier.fillMaxWidth(), enabled = selectedTerritoryId == null)
                }
                if (matchedCafe != null && existingContact != null) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        androidx.compose.material3.Checkbox(checked = addNewContact, onCheckedChange = {
                            addNewContact = it
                            if (it) { selectedContactId = null; contactName = ""; contactPhone = "" }
                            else { selectedContactId = existingContact.optString("id"); contactName = existingContact.optString("full_name"); contactPhone = existingContact.optString("phone") }
                            preview = false
                        })
                        Text("افزودن مخاطب جدید به این مشتری")
                    }
                }
                OutlinedTextField(contactName, { contactName = it; preview = false }, label = { Text("نام مدیر / مخاطب") }, modifier = Modifier.fillMaxWidth(), enabled = addNewContact || existingContact == null)
                OutlinedTextField(contactPhone, { contactPhone = it; preview = false }, label = { Text("شماره ثابت / تماس دوم") }, modifier = Modifier.fillMaxWidth(), enabled = addNewContact || existingContact == null)
                if (onPrepared == null) {
                    OutlinedTextField(consumption, { consumption = it; preview = false }, label = { Text("مصرف ماهانه (کیلوگرم)") }, modifier = Modifier.fillMaxWidth(), enabled = matchedCafe == null)
                if (consumption.isNotBlank() && (parseNativeDecimal(consumption)?.let { it >= java.math.BigDecimal.ZERO } != true)) Text("مصرف ماهانه باید عدد نامنفی باشد.", color = MaterialTheme.colorScheme.error, style = MaterialTheme.typography.bodySmall)
                    OutlinedTextField(supplier, { supplier = it; preview = false }, label = { Text("تأمین‌کننده فعلی") }, modifier = Modifier.fillMaxWidth(), enabled = matchedCafe == null)
                }
                OutlinedTextField(needs, { needs = it; preview = false }, label = { Text("لاین / محصولات مصرفی") }, modifier = Modifier.fillMaxWidth(), enabled = matchedCafe == null)
                if (onPrepared == null) {
                Text("وضعیت همکاری", fontWeight = FontWeight.SemiBold)
                Box {
                    OutlinedButton(onClick = { statusMenu = true }, modifier = Modifier.fillMaxWidth()) { Text(cooperationLabel(cooperationStatus)) }
                    DropdownMenu(expanded = statusMenu, onDismissRequest = { statusMenu = false }) {
                        listOf("active","near_purchase","negotiation","temporarily_paused","unsuccessful").forEach { value ->
                            DropdownMenuItem(text = { Text(cooperationLabel(value)) }, onClick = {
                                cooperationStatus = value
                                preview = false
                                statusMenu = false
                                if (value == "unsuccessful" && followupDate.isBlank()) {
                                    followupDate = JalaliCalendar.addDays(JalaliCalendar.fromGregorian(LocalDate.now(ZoneId.of("Asia/Tehran"))), noCooperationDelay.toLong())
                                }
                            })
                        }
                    }
                }
                Text("سطح کافه", fontWeight = FontWeight.SemiBold)
                Box {
                    OutlinedButton(onClick = { gradeMenu = true }, modifier = Modifier.fillMaxWidth()) { Text(cafeGrade.ifBlank { "ثبت نشده" }) }
                    DropdownMenu(expanded = gradeMenu, onDismissRequest = { gradeMenu = false }) {
                        listOf("","A+","A","B+","B","C").forEach { value ->
                            DropdownMenuItem(text = { Text(value.ifBlank { "ثبت نشده" }) }, onClick = { cafeGrade = value; preview = false; gradeMenu = false })
                        }
                    }
                }
                if (cooperationStatus == "unsuccessful") {
                    Text("فاصله پیگیری بعدی", fontWeight = FontWeight.SemiBold)
                    Box {
                        OutlinedButton(onClick = { delayMenu = true }, modifier = Modifier.fillMaxWidth()) { Text("$noCooperationDelay روز") }
                        DropdownMenu(expanded = delayMenu, onDismissRequest = { delayMenu = false }) {
                            listOf("30","90","180").forEach { value ->
                                DropdownMenuItem(text = { Text("$value روز") }, onClick = {
                                    noCooperationDelay = value
                                    preview = false
                                    followupDate = JalaliCalendar.addDays(JalaliCalendar.fromGregorian(LocalDate.now(ZoneId.of("Asia/Tehran"))), value.toLong())
                                    delayMenu = false
                                })
                            }
                        }
                    }
                }
                }
                Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(
                        followupDate,
                        { followupDate = it; followupRegistered = false; preview = false },
                        label = { Text("مراجعه بعدی — تاریخ شمسی تهران") },
                        placeholder = { Text("۱۴۰۵/۱۰/۰۸") },
                        modifier = Modifier.weight(1f),
                        singleLine = true
                    )
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-126", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-59", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                        try {
                            require(followupDate.isNotBlank()) { "ابتدا تاریخ شمسی مراجعه بعدی را وارد کن." }
                            val selected = JalaliCalendar.toGregorian(followupDate)
                            val today = LocalDate.now(ZoneId.of("Asia/Tehran"))
                            require(!selected.isBefore(today)) { "تاریخ مراجعه بعدی نمی‌تواند قبل از امروز تهران باشد." }
                            followupRegistered = true
                            error = ""
                        } catch (e: Exception) {
                            followupRegistered = false
                            error = e.message ?: "تاریخ شمسی معتبر نیست."
                        }
                    }) { Text(if (followupRegistered) "در انتظار ثبت نهایی" else "افزودن به مأموریت‌ها") }
                }
                OutlinedTextField(
                    followupDetails,
                    { followupDetails = it; preview = false },
                    label = { Text("اقدام بعدی / جزئیات پیگیری") },
                    modifier = Modifier.fillMaxWidth(),
                    minLines = 2
                )
                OutlinedTextField(report, { report = it; preview = false }, label = { Text("خلاصه مذاکره و نتیجه ویزیت") }, modifier = Modifier.fillMaxWidth(), minLines = 3)
                if (onPrepared != null) {
                    Text("احتمال تبدیل مشتری", fontWeight = FontWeight.SemiBold)
                    Box {
                        OutlinedButton(onClick = { conversionProbabilityMenu = true }, modifier = Modifier.fillMaxWidth()) {
                            Text(when (conversionProbability) {
                                "near_purchase" -> "نزدیک به خرید"
                                "low_interest" -> "تمایل کم"
                                "unknown" -> "نامشخص"
                                else -> "انتخاب احتمال تبدیل"
                            })
                        }
                        DropdownMenu(expanded = conversionProbabilityMenu, onDismissRequest = { conversionProbabilityMenu = false }) {
                            listOf("near_purchase" to "نزدیک به خرید", "low_interest" to "تمایل کم", "unknown" to "نامشخص").forEach { (value, label) ->
                                DropdownMenuItem(text = { Text(label) }, onClick = {
                                    conversionProbability = value
                                    preview = false
                                    conversionProbabilityMenu = false
                                })
                            }
                        }
                    }
                }
                if (matchedCafe == null && onPrepared == null) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        androidx.compose.material3.Checkbox(checked = createProfile, onCheckedChange = { createProfile = it; preview = false })
                        Text("پس از تأیید، پرونده مشتری نیز ساخته شود")
                    }
                }
                if (preview) {
                    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "activity-card-28", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                        Column(Modifier.padding(10.dp)) {
                            Text("پیش‌نمایش نهایی", fontWeight = FontWeight.Bold)
                            Text("تاریخ ثبت: $previewVisitDate")
                            Text("مشتری: $name")
                            Text("محدوده: $area")
                            Text("گزارش: $report")
                            if (onPrepared != null) {
                                Text("احتمال تبدیل: " + when (conversionProbability) {
                                    "near_purchase" -> "نزدیک به خرید"
                                    "low_interest" -> "تمایل کم"
                                    "unknown" -> "نامشخص"
                                    else -> "ثبت نشده"
                                })
                            } else {
                                Text("وضعیت: ${cooperationLabel(cooperationStatus)} • سطح کافه: ${cafeGrade.ifBlank { "ثبت نشده" }}")
                            }
                            if (followupDate.isNotBlank() && followupRegistered) Text("مراجعه بعدی: $followupDate • پس از تأیید نهایی به مأموریت‌ها افزوده می‌شود.")
                            Text(if (matchedCafe != null) "گزارش به شناسه همین پروفایل موجود متصل می‌شود." else if (createProfile) "پرونده جدید با شناسه مستقل ساخته می‌شود." else "گزارش مستقل ثبت می‌شود.")
                        }
                    }
                }
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        },
        confirmButton = {
            if (!preview) {
                Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-128", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { preview = true }, enabled = !identityNeedsDecision && name.isNotBlank() && report.isNotBlank() && (consumption.isBlank() || parseNativeDecimal(consumption)?.let { it >= java.math.BigDecimal.ZERO } == true) && (onPrepared == null || conversionProbability in setOf("near_purchase","low_interest","unknown")) && (followupDate.isBlank() || followupRegistered)) { Text("پیش‌نمایش") }
            } else {
                Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-129", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    if (organizationId.isNullOrBlank()) { error = "سازمان فعال پیدا نشد."; return@Button }
                    busy = true
                    scope.launch {
                        try {
                            val cafe = JSONObject()
                                .put("name", name.trim())
                                .put("address", address.trim())
                                .put("phone", phone.trim())
                                .put("monthly_consumption_kg", parseNativeDecimal(consumption)?.toPlainString() ?: JSONObject.NULL)
                                .put("current_supplier", supplier.trim())
                                .put("needs_summary", needs.trim())
                                .put("neighborhood", area.trim())
                                .put("city", "تهران")
                            val contact = if (addNewContact && (contactName.isNotBlank() || contactPhone.isNotBlank())) JSONObject()
                                .put("full_name", contactName.trim())
                                .put("phone", contactPhone.trim())
                                .put("role_title", "مدیر / مخاطب")
                                .put("contact_role", "manager")
                                .put("is_decision_maker", false) else null
                            val serverNow = if (followupDate.isNotBlank()) {
                                val time = api.function(JSONObject().put("action", "server_time").put("module_key", "taj.crm"))
                                Instant.parse(time.getString("server_now"))
                            } else Instant.now()
                            val followupIso = if (followupDate.isNotBlank() && followupRegistered) {
                                val followupLocalDate = JalaliCalendar.toGregorian(followupDate)
                                val todayTehran = LocalDate.ofInstant(serverNow, ZoneId.of("Asia/Tehran"))
                                require(!followupLocalDate.isBefore(todayTehran)) { "تاریخ مراجعه بعدی نمی‌تواند قبل از امروز تهران باشد." }
                                followupLocalDate.atTime(10, 0).atZone(ZoneId.of("Asia/Tehran")).toInstant().toString()
                            } else null
                            val followup = followupIso?.let {
                                JSONObject().put("due_at", it).put("title", "پیگیری $name").put("details", followupDetails.trim())
                            } ?: JSONObject.NULL
                            val visit = JSONObject()
                                .put("visit_type", if (matchedCafe == null) "new" else "existing")
                                .put("report_text", report.trim())
                                .put("conversion_probability", if (onPrepared != null) conversionProbability else JSONObject.NULL)
                                .put("cooperation_status", cooperationStatus)
                                .put("cooperation_status_note", if (cooperationStatus == "unsuccessful") "عدم همکاری؛ پیگیری مجدد پس از $noCooperationDelay روز" else JSONObject.NULL)
                                .put("cafe_grade", if (cafeGrade.isBlank()) JSONObject.NULL else cafeGrade)
                                .put("no_cooperation_followup_days", if (cooperationStatus == "unsuccessful") noCooperationDelay.toInt() else JSONObject.NULL)
                                .put("follow_up_at", followupIso ?: JSONObject.NULL)
                            val payload = JSONObject()
                                .put("action", "crm_commit")
                                .put("module_key", "taj.crm")
                                .put("confirm_final_write", true)
                                .put("organization_id", organizationId)
                                .put("operation_id", UUID.randomUUID().toString())
                                .put("territory_id", selectedTerritoryId ?: JSONObject.NULL)
                                .put("territory", JSONObject().put("name", area.trim()).put("north_boundary", north.trim()).put("south_boundary", south.trim()).put("east_boundary", east.trim()).put("west_boundary", west.trim()))
                                .put("cafe_id", matchedCafe?.optString("id")?.takeIf { it.isNotBlank() } ?: JSONObject.NULL)
                                .put("create_profile", matchedCafe == null && createProfile)
                                .put("cafe", cafe)
                                .put("contact_id", if (matchedCafe != null && !addNewContact) selectedContactId ?: JSONObject.NULL else JSONObject.NULL)
                                .put("contact", contact ?: JSONObject.NULL)
                                .put("update_profile", false)
                                .put("visit", visit)
                                .put("followup", followup)
                                .put("events", JSONArray().put(JSONObject().put("stage_key", "confirm").put("event_type", "crm_visit_committed").put("result_status", "succeeded").put("payload", JSONObject().put("source", "android_native"))))
                            if (onPrepared != null) {
                                onPrepared.invoke(payload)
                                store.clearNativeDrafts(userId, formKey)
                                onSaved()
                                onDismiss()
                                return@launch
                            }
                            val saved = api.function(payload)
                            val resultData = saved.optJSONObject("data") ?: throw IllegalStateException("شناسه گزارش از سرور برنگشت.")
                            val reportId = resultData.optString("visit_report_id")
                            if (reportId.isBlank()) throw IllegalStateException("شناسه گزارش معتبر نیست.")
                            val verified = api.read("taj.crm", "visit_reports", 1, JSONObject().put("id", reportId))
                            if (verified.length() == 0) throw IllegalStateException("ثبت ارسال شد اما بازخوانی مستقل گزارش تأیید نشد؛ دوباره ثبت نکن.")
                            val savedCafeId = resultData.optString("cafe_id")
                            if (matchedCafe != null || createProfile) {
                                if (savedCafeId.isBlank()) throw IllegalStateException("شناسه پرونده مشتری برنگشت؛ دوباره ثبت نکن.")
                                val cafeRows = api.read("taj.crm", "cafes", 1, JSONObject().put("id", savedCafeId))
                                if (cafeRows.length() == 0) throw IllegalStateException("بازخوانی مستقل پرونده مشتری تأیید نشد؛ دوباره ثبت نکن.")
                            }
                            store.clearNativeDrafts(userId, formKey)
                            onSaved()
                        } catch (e: Exception) {
                            error = e.message ?: "ثبت گزارش ناموفق بود."
                            preview = false
                        } finally {
                            busy = false
                        }
                    }
                }, enabled = !busy) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی و ثبت") }
            }
        },
        dismissButton = { TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-130", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-60", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = onDismiss) { Text("بستن") } }
    )

    if (showIdentityConfirmation) {
        val candidate = identityCandidates.getOrNull(selectedIdentityIndex)
        val candidateContacts = candidate?.let { cafe ->
            (0 until contacts.length()).mapNotNull { contacts.optJSONObject(it) }
                .filter { it.optString("cafe_id") == cafe.optString("id") }
        }.orEmpty()
        val manager = candidateContacts.firstOrNull { it.optBoolean("is_primary", false) } ?: candidateContacts.firstOrNull()
        val numbers = (listOf(candidate?.optString("phone").orEmpty()) + candidateContacts.map { it.optString("phone") })
            .filter { it.isNotBlank() }.distinct()
        AlertDialog(
            onDismissRequest = {},
            title = { Text(if (candidate != null) "آیا منظورتان کافه ${candidate.optString("name")} است؟" else "تأیید هویت کافه") },
            text = {
                Column(Modifier.heightIn(max = 420.dp).verticalScroll(rememberScrollState())) {
                    if (identityCandidates.size > 1) {
                        Text("چند کافه با نام مشابه پیدا شد؛ شناسه درست را انتخاب کن.")
                        identityCandidates.forEachIndexed { index, cafe ->
                            TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-131", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-61", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { selectedIdentityIndex = index }) {
                                Text((if (index == selectedIdentityIndex) "● " else "○ ") + cafe.optString("name") + " • " + cafe.optString("cafe_code", cafe.optString("id")))
                            }
                        }
                    }
                    if (candidate != null) {
                        Text("شناسه مشتری: ${candidate.optString("cafe_code").ifBlank { candidate.optString("id") }}")
                        Text("نام کافه: ${candidate.optString("name")}")
                        Text("نام مدیر: ${manager?.optString("full_name").orEmpty().ifBlank { "ثبت نشده" }}")
                        Text("آدرس: ${candidate.optString("address").ifBlank { "ثبت نشده" }}")
                        Text("شماره‌های تماس: ${numbers.joinToString("، ").ifBlank { "ثبت نشده" }}")
                        Text("لاین مصرفی: ${candidate.optString("needs_summary").ifBlank { "ثبت نشده" }}")
                        Text("مصرف ماهانه: ${candidate.optString("monthly_consumption_kg").ifBlank { "ثبت نشده" }} کیلوگرم")
                        Text("تأمین‌کننده فعلی: ${candidate.optString("current_supplier").ifBlank { "ثبت نشده" }}")
                    }
                }
            },
            confirmButton = {
                Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-132", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    val cafe = candidate ?: return@Button
                    matchedCafe = cafe
                    name = cafe.optString("name")
                    address = cafe.optString("address")
                    phone = cafe.optString("phone")
                    consumption = cafe.optString("monthly_consumption_kg")
                    supplier = cafe.optString("current_supplier")
                    needs = cafe.optString("needs_summary")
                    if (onPrepared == null) {
                        val matchedTerritory = (0 until territories.length()).mapNotNull { territories.optJSONObject(it) }
                            .firstOrNull { it.optString("id") == cafe.optString("territory_id") }
                            ?: territoryForNeighborhood(cafe.optString("neighborhood"))
                        area = cafe.optString("neighborhood").ifBlank { matchedTerritory?.optString("name").orEmpty() }
                        selectedNeighborhoodName = area
                        selectedTerritoryId = matchedTerritory?.optString("id")
                        if (matchedTerritory != null) {
                            north = matchedTerritory.optString("north_boundary")
                            south = matchedTerritory.optString("south_boundary")
                            east = matchedTerritory.optString("east_boundary")
                            west = matchedTerritory.optString("west_boundary")
                        }
                    }
                    contactName = manager?.optString("full_name").orEmpty()
                    contactPhone = numbers.firstOrNull { it != phone }.orEmpty()
                    selectedContactId = manager?.optString("id")
                    addNewContact = false
                    createProfile = false
                    identityNeedsDecision = false
                    showIdentityConfirmation = false
                    rejectedIdentityQuery = ""
                    preview = false
                    error = ""
                }, enabled = candidate != null) { Text("تأیید؛ همین کافه است") }
            },
            dismissButton = {
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-activity-133", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-activity-62", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    rejectedIdentityQuery = normalizeCafeIdentity(name)
                    matchedCafe = null
                    selectedContactId = null
                    addNewContact = true
                    createProfile = true
                    identityNeedsDecision = false
                    showIdentityConfirmation = false
                    preview = false
                }) { Text("عدم تأیید؛ کافه جدید است") }
            }
        )
    }
}

private fun notificationPermissionGranted(context: android.content.Context): Boolean {
    val runtimeGranted = Build.VERSION.SDK_INT < 33 ||
        ContextCompat.checkSelfPermission(context, Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED
    val appEnabled = NotificationManagerCompat.from(context).areNotificationsEnabled()
    val channelEnabled = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
        val manager = context.getSystemService(android.content.Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.getNotificationChannel("alfa_dragon_taj_reminders")?.importance != NotificationManager.IMPORTANCE_NONE
    } else true
    return runtimeGranted && appEnabled && channelEnabled
}

private fun notificationStatus(context: android.content.Context): String =
    if (!notificationPermissionGranted(context)) "denied"
    else if (Build.VERSION.SDK_INT < 33) "unsupported"
    else "granted"

private fun tablesFor(moduleKey: String): List<String> = when (moduleKey) {
    "taj.crm" -> listOf("cafes", "customer_contacts", "visit_reports", "territories", "territory_neighborhoods", "customer_followups", "taj_neighborhood_catalog", "operation_events", "generated_documents")
    "taj.products" -> listOf("products", "product_price_versions")
    "taj.sales" -> listOf("cafes", "products", "product_price_versions", "invoices", "invoice_items", "taj_sales_targets", "generated_documents")
    "taj.missions" -> listOf("operational_missions", "daily_missions", "mission_stops", "mission_requirements", "cafes", "customer_contacts", "customer_followups", "territories", "operation_events", "notifications", "followup_notifications")
    "taj.reports" -> listOf("visit_reports", "cafes", "invoices", "invoice_items", "operational_missions", "customer_followups")
    "taj.actions" -> listOf("cafes", "customer_contacts", "customer_followups", "operational_missions", "mission_stops", "notifications", "followup_notifications", "operation_events")
    else -> listOf("organizations")
}

private fun formatJalaliDate(value: String): String {
    if (value.isBlank()) return "—"
    val zone = ZoneId.of("Asia/Tehran")
    val date = runCatching { OffsetDateTime.parse(value).atZoneSameInstant(zone).toLocalDate() }
        .recoverCatching { java.time.Instant.parse(value).atZone(zone).toLocalDate() }
        .recoverCatching { LocalDate.parse(value.take(10)) }
        .getOrNull() ?: return value
    return JalaliCalendar.fromGregorian(date)
}

private fun normalizeArea(value: String): String =
    value.trim().lowercase().replace('ي','ی').replace('ك','ک').replace(Regex("\\s+"), " ")

private fun moneyToman(value: Double): String =
    NumberFormat.getNumberInstance(Locale("fa", "IR")).format(value.toLong()) + " تومان"

private fun cooperationLabel(value: String): String = when (value) {
    "active" -> "مشتری فعال"
    "near_purchase" -> "نزدیک به خرید • پیگیری خیلی جدی"
    "negotiation" -> "در حال مذاکره • پیگیری نامشخص"
    "temporarily_paused" -> "فعلاً متوقف"
    "unsuccessful" -> "عدم همکاری"
    else -> "ثبت نشده"
}

private fun moduleTitle(key: String): String = when (key) {
    "taj.products" -> "محصولات TAJ"
    "taj.sales" -> "فروش و فاکتورها"
    "taj.missions" -> "مأموریت‌ها و مسیرها"
    "taj.reports" -> "گزارش‌های مدیریتی"
    "taj.actions" -> "اقدامات و پیگیری‌ها"
    else -> key
}
