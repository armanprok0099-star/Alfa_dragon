package com.alfadragon.app

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import org.json.JSONArray
import org.json.JSONObject
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

data class AuthSession(
    val accessToken: String,
    val refreshToken: String,
    val userId: String,
    val email: String,
    val expiresAt: Long
)

class SecureSessionStore(context: Context) {
    private val prefs = context.getSharedPreferences("alfa_dragon_secure_state", Context.MODE_PRIVATE)
    private val alias = "alfa_dragon_session_aes_v1"

    private fun secretKey(): SecretKey {
        val keyStore = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        if (keyStore.containsAlias(alias)) return keyStore.getKey(alias, null) as SecretKey
        val generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore")
        generator.init(
            KeyGenParameterSpec.Builder(
                alias,
                KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT
            )
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setRandomizedEncryptionRequired(true)
                .build()
        )
        return generator.generateKey()
    }

    private fun encrypt(value: String): String {
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.ENCRYPT_MODE, secretKey())
        val encrypted = cipher.doFinal(value.toByteArray(Charsets.UTF_8))
        return Base64.encodeToString(cipher.iv + encrypted, Base64.NO_WRAP)
    }

    private fun decrypt(value: String): String {
        val bytes = Base64.decode(value, Base64.NO_WRAP)
        require(bytes.size > 12) { "Encrypted value is invalid" }
        val iv = bytes.copyOfRange(0, 12)
        val payload = bytes.copyOfRange(12, bytes.size)
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.DECRYPT_MODE, secretKey(), GCMParameterSpec(128, iv))
        return String(cipher.doFinal(payload), Charsets.UTF_8)
    }

    fun saveSession(session: AuthSession) {
        val json = JSONObject()
            .put("access_token", session.accessToken)
            .put("refresh_token", session.refreshToken)
            .put("user_id", session.userId)
            .put("email", session.email)
            .put("expires_at", session.expiresAt)
        putSecret("session", json.toString())
        putSecretSync("last_auth_email", session.email)
    }

    fun lastAuthEmail(): String = getSecret("last_auth_email").orEmpty()

    fun readSession(): AuthSession? = runCatching {
        val raw = getSecret("session") ?: return null
        val json = JSONObject(raw)
        AuthSession(
            accessToken = json.getString("access_token"),
            refreshToken = json.getString("refresh_token"),
            userId = json.getString("user_id"),
            email = json.optString("email"),
            expiresAt = json.optLong("expires_at", 0L)
        )
    }.getOrNull()

    fun clearSession() {
        prefs.edit().remove("session").apply()
    }

    fun deviceIdentity(): String {
        getSecret("device_identity")?.takeIf { it.length >= 16 }?.let { return it }
        val value = java.util.UUID.randomUUID().toString()
        putSecret("device_identity", value)
        return value
    }

    fun setupCompleted(userId: String): Boolean = getSecret("setup_completed:$userId") == "true"
    fun setSetupCompleted(userId: String, value: Boolean) = putSecretSync("setup_completed:$userId", value.toString())
    fun backgroundConsent(userId: String): Boolean = getSecret("background_consent:$userId") == "true"
    fun setBackgroundConsent(userId: String, value: Boolean) = putSecretSync("background_consent:$userId", value.toString())
    fun lastModule(userId: String): String = getSecret("last_module:$userId") ?: "taj"
    fun setLastModule(userId: String, value: String) = putSecretSync("last_module:$userId", value)
    fun pdfDirectoryUri(userId: String): String? = getSecret("pdf_directory_uri:$userId")
    fun setPdfDirectoryUri(userId: String, uri: String?) {
        val key = "pdf_directory_uri:$userId"
        if (uri.isNullOrBlank()) prefs.edit().remove(key).apply() else putSecretSync(key, uri)
    }
    fun nativeDraft(userId: String, formKey: String): String? =
        getSecret("native_draft:$userId:$formKey")
    fun setNativeDraft(userId: String, formKey: String, value: String): Boolean =
        putSecretSync("native_draft:$userId:$formKey", value)
    fun nativeDraftKeys(userId: String, formKeyPrefix: String): List<String> {
        val prefix = "native_draft:$userId:$formKeyPrefix"
        return prefs.all.keys.filter { it.startsWith(prefix) && !it.endsWith(":_touched") }
            .map { it.removePrefix("native_draft:$userId:") }.sorted()
    }
    fun hasNativeDraft(userId: String, formKeyPrefix: String): Boolean =
        prefs.all.keys.filter { it.startsWith("native_draft:$userId:$formKeyPrefix") && it.endsWith(":_touched") }
            .any { getSecret(it) == "true" }
    fun clearNativeDraft(userId: String, formKey: String) {
        prefs.edit().remove("native_draft:$userId:$formKey").commit()
    }
    fun clearNativeDrafts(userId: String, formKeyPrefix: String) {
        val prefix = "native_draft:$userId:$formKeyPrefix"
        val editor = prefs.edit()
        prefs.all.keys.filter { it.startsWith(prefix) }.forEach(editor::remove)
        editor.commit()
    }
    fun lastNativeDialog(userId: String, moduleKey: String): String? =
        getSecret("native_dialog:$userId:$moduleKey")
    fun setLastNativeDialog(userId: String, moduleKey: String, dialogKey: String?) {
        val key = "native_dialog:$userId:$moduleKey"
        if (dialogKey.isNullOrBlank()) prefs.edit().remove(key).commit() else putSecretSync(key, dialogKey)
    }
    fun lastNativeDialogPayload(userId: String, moduleKey: String): String? =
        getSecret("native_dialog_payload:$userId:$moduleKey")
    fun setLastNativeDialogPayload(userId: String, moduleKey: String, payload: String?) {
        val key = "native_dialog_payload:$userId:$moduleKey"
        if (payload.isNullOrBlank()) prefs.edit().remove(key).commit() else putSecretSync(key, payload)
    }
    fun lastNotificationAt(): String = getSecret("last_notification_at") ?: "1970-01-01T00:00:00Z"
    fun setLastNotificationAt(value: String) = putSecret("last_notification_at", value)
    fun hasSeenNotification(userId: String, id: String): Boolean =
        runCatching { JSONArray(getSecret("seen_notifications:$userId") ?: "[]").let { array -> (0 until array.length()).any { array.optString(it) == id } } }.getOrDefault(false)

    fun markSeenNotification(userId: String, id: String) {
        val key = "seen_notifications:$userId"
        val ids = runCatching { JSONArray(getSecret(key) ?: "[]") }.getOrElse { JSONArray() }
        if ((0 until ids.length()).any { ids.optString(it) == id }) return
        val next = JSONArray()
        val start = (ids.length() - 249).coerceAtLeast(0)
        for (index in start until ids.length()) next.put(ids.optString(index))
        next.put(id)
        putSecret(key, next.toString())
    }

    private fun putSecret(key: String, value: String) {
        prefs.edit().putString(key, encrypt(value)).apply()
    }

    private fun putSecretSync(key: String, value: String): Boolean =
        prefs.edit().putString(key, encrypt(value)).commit()

    private fun getSecret(key: String): String? =
        prefs.getString(key, null)?.let { runCatching { decrypt(it) }.getOrNull() }
}
