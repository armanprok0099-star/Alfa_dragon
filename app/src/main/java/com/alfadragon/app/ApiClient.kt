package com.alfadragon.app

import android.os.Build
import android.net.Uri
import java.net.URLEncoder
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import org.json.JSONArray
import org.json.JSONObject
import org.json.JSONTokener
import java.io.IOException
import java.util.concurrent.TimeUnit
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

class ApiClient(private val store: SecureSessionStore) {
    companion object {
        const val BASE_URL = "https://lfzpyxfpktkpoemsivyj.supabase.co"
        const val PUBLISHABLE_KEY = "sb_publishable_Fp0EjfWghuJWp9S_kbBrIA_czJOMBHZ"
        private val JSON = "application/json; charset=utf-8".toMediaType()
    }

    private val client = OkHttpClient.Builder()
        .connectTimeout(20, TimeUnit.SECONDS)
        .readTimeout(30, TimeUnit.SECONDS)
        .writeTimeout(20, TimeUnit.SECONDS)
        .build()

    suspend fun sendMagicLink(email: String) = withContext(Dispatchers.IO) {
        val normalized = email.trim()
        require(normalized.matches(Regex("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$"))) { "ایمیل معتبر وارد کن." }
        val redirect = URLEncoder.encode("alfadragon://auth/callback", Charsets.UTF_8.name())
        postJson("$BASE_URL/auth/v1/otp?redirect_to=$redirect", JSONObject().put("email", normalized).put("create_user", false), null)
    }

    suspend fun completeMagicLink(callbackUrl: String): AuthSession = withContext(Dispatchers.IO) {
        val callback = Uri.parse(callbackUrl)
        val params = callback.fragment?.let { Uri.parse("https://callback.invalid/?$it") } ?: callback
        val accessToken = params.getQueryParameter("access_token")
            ?: throw IOException(params.getQueryParameter("error_description") ?: "لینک ورود معتبر نیست یا منقضی شده است.")
        val refreshToken = params.getQueryParameter("refresh_token")
            ?: throw IOException("توکن تمدید نشست در لینک ورود وجود ندارد.")
        val expiresIn = params.getQueryParameter("expires_in")?.toLongOrNull() ?: 3600L
        val user = getJson("$BASE_URL/auth/v1/user", accessToken)
        val userId = user.optString("id").takeIf { it.isNotBlank() } ?: throw IOException("شناسه حساب از سرور دریافت نشد.")
        val accountEmail = user.optString("email")
        if (accountEmail.isBlank()) throw IOException("ایمیل حساب از سرور دریافت نشد.")
        AuthSession(accessToken, refreshToken, userId, accountEmail, System.currentTimeMillis() / 1000 + expiresIn)
            .also(store::saveSession)
    }

    suspend fun setPassword(password: String) = withContext(Dispatchers.IO) {
        require(password.length >= 12 && password.length <= 128) { "رمز باید بین ۱۲ تا ۱۲۸ نویسه باشد." }
        val ownerResult = try {
            function(JSONObject().put("action", "set_owner_password").put("new_password", password))
        } catch (e: Exception) {
            val ownerActionError = e.message.orEmpty()
            val unsupportedOwnerAction = listOf("OWNER_ONLY", "UNKNOWN_ACTION", "FUNCTION_NOT_FOUND", "404", "not found")
                .any { ownerActionError.contains(it, ignoreCase = true) }
            if (unsupportedOwnerAction) null else throw e
        }
        if (ownerResult != null) {
            if (!ownerResult.optBoolean("password_updated", false)) {
                throw IOException(ownerResult.optString("error").ifBlank { "سرور ثبت رمز اختصاصی را تأیید نکرد." })
            }
            return@withContext
        }

        // Non-owner accounts use the normal authenticated Supabase Auth user-update endpoint.
        val session = validSession()
        val payload = JSONObject().put("password", password)
        val request = Request.Builder()
            .url("$BASE_URL/auth/v1/user")
            .header("apikey", PUBLISHABLE_KEY)
            .header("Authorization", "Bearer ${session.accessToken}")
            .header("Accept", "application/json")
            .put(payload.toString().toRequestBody(JSON))
            .build()
        client.newCall(request).execute().use { response ->
            val text = response.body?.string().orEmpty()
            if (!response.isSuccessful) {
                val detail = runCatching {
                    val body = JSONObject(text)
                    val weakReasons = body.optJSONObject("weak_password")?.optJSONArray("reasons")
                    val reasonText = weakReasons?.let { reasons ->
                        (0 until reasons.length()).map { reasons.optString(it) }.filter { it.isNotBlank() }.joinToString("، ")
                    }.orEmpty()
                    listOf(
                        body.optString("message"), body.optString("msg"), body.optString("error_description"),
                        body.optString("error"), body.optString("code"), reasonText
                    ).filter { it.isNotBlank() && it != "null" }.distinct().joinToString(" • ")
                }.getOrNull()
                val message = detail?.takeIf { it.isNotBlank() }
                    ?: text.take(500).takeIf { it.isNotBlank() }
                    ?: "جزئیات رد درخواست از سرور دریافت نشد."
                if (response.code == 422) throw IOException("سرور تغییر رمز را نپذیرفت (422): $message")
                throw IOException("ثبت رمز اختصاصی ناموفق بود (${response.code}): $message")
            }
        }
    }

    private fun getJson(url: String, accessToken: String): JSONObject {
        val request = Request.Builder()
            .url(url)
            .header("apikey", PUBLISHABLE_KEY)
            .header("Authorization", "Bearer $accessToken")
            .header("Accept", "application/json")
            .get()
            .build()
        client.newCall(request).execute().use { response ->
            val text = response.body?.string().orEmpty()
            if (!response.isSuccessful) throw IOException("اعتبارسنجی لینک ورود ناموفق بود (${response.code}).")
            return JSONObject(text)
        }
    }

    suspend fun signIn(email: String, password: String): AuthSession = withContext(Dispatchers.IO) {
        val payload = JSONObject().put("email", email.trim()).put("password", password)
        val result = postJson("$BASE_URL/auth/v1/token?grant_type=password", payload, null)
        val user = result.optJSONObject("user") ?: throw IOException("پاسخ احراز هویت فاقد کاربر است.")
        val expiresAt = result.optLong("expires_at", System.currentTimeMillis() / 1000 + result.optLong("expires_in", 3600))
        AuthSession(
            accessToken = result.getString("access_token"),
            refreshToken = result.getString("refresh_token"),
            userId = user.getString("id"),
            email = user.optString("email", email),
            expiresAt = expiresAt
        ).also(store::saveSession)
    }

    suspend fun validSession(): AuthSession = withContext(Dispatchers.IO) {
        val current = store.readSession() ?: throw IOException("برای ادامه دوباره وارد حساب شو.")
        if (current.expiresAt > System.currentTimeMillis() / 1000 + 90) return@withContext current
        val refreshed = postJson(
            "$BASE_URL/auth/v1/token?grant_type=refresh_token",
            JSONObject().put("refresh_token", current.refreshToken),
            null
        )
        val user = refreshed.optJSONObject("user")
        val next = AuthSession(
            accessToken = refreshed.getString("access_token"),
            refreshToken = refreshed.optString("refresh_token", current.refreshToken),
            userId = user?.optString("id")?.takeIf { it.isNotBlank() } ?: current.userId,
            email = user?.optString("email")?.takeIf { it.isNotBlank() } ?: current.email,
            expiresAt = refreshed.optLong("expires_at", System.currentTimeMillis() / 1000 + refreshed.optLong("expires_in", 3600))
        )
        store.saveSession(next)
        next
    }

    suspend fun function(payload: JSONObject): JSONObject = withContext(Dispatchers.IO) {
        val session = validSession()
        postJson("$BASE_URL/functions/v1/alfa-dragon-api", payload, session.accessToken)
    }

    suspend fun edgeFunction(name: String, payload: JSONObject): JSONObject = withContext(Dispatchers.IO) {
        require(name.matches(Regex("[a-z0-9-]+"))) { "نام تابع معتبر نیست." }
        val session = validSession()
        postJson("$BASE_URL/functions/v1/$name", payload, session.accessToken)
    }

    suspend fun readPage(moduleKey: String, table: String, limit: Int = 50, filters: JSONObject = JSONObject(), offset: Int = 0): JSONObject =
        function(
            JSONObject()
                .put("action", "read")
                .put("module_key", moduleKey)
                .put("table", table)
                .put("limit", limit.coerceIn(1, 500))
                .put("offset", offset.coerceAtLeast(0))
                .put("filters", filters)
        )

    suspend fun read(moduleKey: String, table: String, limit: Int = 50, filters: JSONObject = JSONObject(), offset: Int = 0): JSONArray =
        readPage(moduleKey, table, limit, filters, offset).optJSONArray("rows") ?: JSONArray()

    suspend fun readAll(moduleKey: String, table: String, pageSize: Int = 500, filters: JSONObject = JSONObject()): JSONArray {
        val combined = JSONArray()
        var offset = 0
        while (true) {
            val page = readPage(moduleKey, table, pageSize, filters, offset)
            val rows = page.optJSONArray("rows") ?: JSONArray()
            for (index in 0 until rows.length()) combined.put(rows.get(index))
            offset += rows.length()
            val total = page.optInt("total_count", offset)
            if (rows.length() == 0 || offset >= total || rows.length() < pageSize) break
        }
        return combined
    }

    suspend fun bootstrap(): JSONObject = function(JSONObject().put("action", "bootstrap"))

    suspend fun rpc(name: String, args: JSONObject): JSONObject = withContext(Dispatchers.IO) {
        require(name.matches(Regex("[a-z_][a-z0-9_]*"))) { "نام عملیات معتبر نیست." }
        val session = validSession()
        val value = postJsonValue("$BASE_URL/rest/v1/rpc/$name", args, session.accessToken)
        when (value) {
            is JSONObject -> value
            is JSONArray -> JSONObject().put("rows", value)
            null -> JSONObject()
            else -> JSONObject().put("data", value)
        }
    }

    suspend fun write(moduleKey: String, table: String, operation: String, record: JSONObject, filters: JSONObject = JSONObject()): JSONObject =
        function(
            JSONObject()
                .put("action", "write")
                .put("module_key", moduleKey)
                .put("table", table)
                .put("operation", operation)
                .put("record", record)
                .put("filters", filters)
                .put("confirm_final_write", true)
        )

    suspend fun upsert(table: String, record: JSONObject, onConflict: String): JSONArray = withContext(Dispatchers.IO) {
        require(table.matches(Regex("[a-z_][a-z0-9_]*"))) { "نام جدول معتبر نیست." }
        require(onConflict.matches(Regex("[a-z_,]+"))) { "کلید تطبیق معتبر نیست." }
        val session = validSession()
        val request = Request.Builder()
            .url("$BASE_URL/rest/v1/$table?on_conflict=$onConflict")
            .header("apikey", PUBLISHABLE_KEY)
            .header("Authorization", "Bearer ${session.accessToken}")
            .header("Accept", "application/json")
            .header("Prefer", "resolution=merge-duplicates,return=representation")
            .post(record.toString().toRequestBody(JSON))
            .build()
        client.newCall(request).execute().use { response ->
            val text = response.body?.string().orEmpty()
            if (!response.isSuccessful) {
                val detail = runCatching { JSONObject(text).optString("message").ifBlank { JSONObject(text).optString("error") } }.getOrNull()
                throw IOException(detail?.takeIf { it.isNotBlank() } ?: "ذخیره امن ناموفق بود (${response.code}).")
            }
            when (val value = JSONTokener(text).nextValue()) {
                is JSONArray -> value
                is JSONObject -> JSONArray().put(value)
                else -> JSONArray()
            }
        }
    }

    suspend fun registerDevice(consent: Boolean?, setupCompleted: Boolean, backgroundStatus: String?, notificationPermission: String, backgroundRestricted: Boolean, batteryOptimizationExempt: Boolean): JSONObject {
        val payload = JSONObject()
            .put("action", "device_register")
            .put("module_key", "taj.crm")
            .put("identity", store.deviceIdentity())
            .put("device_type", "android_native")
            .put("device_label", "ALFA DRAGON • ${Build.MANUFACTURER} ${Build.MODEL}".take(120))
            .put("device_model", "${Build.MANUFACTURER} ${Build.MODEL}".take(120))
            .put("os_version", "Android ${Build.VERSION.RELEASE} (API ${Build.VERSION.SDK_INT})")
            .put("app_version", "1.0.0")
            .put("notification_permission", notificationPermission)
            .put("push_enabled", false)
            .put("permission_setup_completed", setupCompleted)
            .put("background_execution_allowed", !backgroundRestricted)
            .put("background_restricted", backgroundRestricted)
            .put("battery_optimization_exempt", batteryOptimizationExempt)
        // Null means "not yet known on this installation": preserve the server's
        // prior consent/status instead of accidentally revoking it during bootstrap.
        if (consent != null) payload.put("background_sync_consent", consent)
        if (backgroundStatus != null) payload.put("background_sync_status", backgroundStatus)
        val response = function(payload)
        val devices = response.optJSONArray("devices")
            ?: throw IOException("سرور ثبت دستگاه را تأیید نکرد؛ همگام‌سازی پس‌زمینه فعال نشد.")
        if (!response.optBoolean("registered") || devices.length() == 0) {
            throw IOException("ثبت دستگاه در سازمان فعال حساب تأیید نشد.")
        }
        val device = devices.optJSONObject(0)
            ?: throw IOException("پاسخ ثبت دستگاه معتبر نیست.")
        val mismatches = mutableListOf<String>()
        if (device.optString("device_type") != "android_native") mismatches += "device_type"
        if (!device.has("permission_setup_completed")) {
            mismatches += "permission_setup_completed_missing"
        } else {
            val serverSetupCompleted = device.optBoolean("permission_setup_completed")
            // Server setup completion is monotonic. A reinstall may lose local preferences;
            // the authenticated server record is authoritative and must not trigger a false mismatch.
            if (serverSetupCompleted) {
                store.readSession()?.userId?.let { store.setSetupCompleted(it, true) }
            } else if (setupCompleted) {
                mismatches += "permission_setup_completed"
            }
        }
        if (!device.has("background_sync_consent")) {
            mismatches += "background_sync_consent_missing"
        } else {
            val serverConsent = device.optBoolean("background_sync_consent")
            if (consent != null && serverConsent != consent) mismatches += "background_sync_consent"
            store.readSession()?.userId?.let { store.setBackgroundConsent(it, serverConsent) }
        }
        if (!device.has("background_sync_status")) mismatches += "background_sync_status_missing"
        else if (backgroundStatus != null && device.optString("background_sync_status") != backgroundStatus) mismatches += "background_sync_status"
        if (!device.has("background_execution_allowed") || device.optBoolean("background_execution_allowed") != !backgroundRestricted) mismatches += "background_execution_allowed"
        if (!device.has("background_restricted") || device.optBoolean("background_restricted") != backgroundRestricted) mismatches += "background_restricted"
        if (!device.has("battery_optimization_exempt") || device.optBoolean("battery_optimization_exempt") != batteryOptimizationExempt) mismatches += "battery_optimization_exempt"
        if (mismatches.isNotEmpty()) {
            throw IOException("تطبیق ثبت دستگاه ناموفق بود (${mismatches.joinToString("، ")}). پاسخ سرور و نسخه Native باید هم‌قرارداد باشند؛ همگام‌سازی فعال نشد.")
        }
        return response
    }

    private fun postJson(url: String, payload: JSONObject, accessToken: String?): JSONObject {
        return postJsonValue(url, payload, accessToken) as? JSONObject
            ?: throw IOException("پاسخ سرور در قالب مورد انتظار نبود.")
    }

    private fun postJsonValue(url: String, payload: JSONObject, accessToken: String?): Any? {
        val request = Request.Builder()
            .url(url)
            .header("apikey", PUBLISHABLE_KEY)
            .header("Accept", "application/json")
            .apply { if (accessToken != null) header("Authorization", "Bearer $accessToken") }
            .post(payload.toString().toRequestBody(JSON))
            .build()
        client.newCall(request).execute().use { response ->
            val text = response.body?.string().orEmpty()
            if (!response.isSuccessful) {
                val detail = runCatching {
                    val error = JSONObject(text)
                    error.optString("message").ifBlank { error.optString("error") }
                }.getOrNull()
                throw IOException(detail?.takeIf { it.isNotBlank() } ?: "ارتباط امن با سرور ناموفق بود (${response.code}).")
            }
            return if (text.isBlank()) null else JSONTokener(text).nextValue()
        }
    }
}
