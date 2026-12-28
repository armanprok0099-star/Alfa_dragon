package com.alfadragon.app

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import androidx.work.Constraints
import androidx.work.CoroutineWorker
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.NetworkType
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.WorkerParameters
import org.json.JSONObject
import java.time.Instant
import java.util.concurrent.TimeUnit
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

class BackgroundSyncWorker(
    appContext: Context,
    params: WorkerParameters
) : CoroutineWorker(appContext, params) {
    override suspend fun doWork(): Result {
        val store = SecureSessionStore(applicationContext)
        val session = store.readSession() ?: return Result.success()
        if (!store.backgroundConsent(session.userId)) return Result.success()
        // Never start work while Android reports this app as background-restricted.
        if (DeviceBackgroundState.isBackgroundRestricted(applicationContext)) {
            runCatching {
                val runtimeGranted = Build.VERSION.SDK_INT < 33 ||
                    ContextCompat.checkSelfPermission(applicationContext, Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED
                val appEnabled = NotificationManagerCompat.from(applicationContext).areNotificationsEnabled()
                val notificationState = if (runtimeGranted && appEnabled) "granted" else if (Build.VERSION.SDK_INT >= 33) "denied" else "unsupported"
                ApiClient(store).registerDevice(
                    consent = true,
                    setupCompleted = store.setupCompleted(session.userId),
                    backgroundStatus = "restricted",
                    notificationPermission = notificationState,
                    backgroundRestricted = true,
                    batteryOptimizationExempt = DeviceBackgroundState.isIgnoringBatteryOptimizations(applicationContext)
                )
            }
            // Periodic work never terminates on Result.failure; cancel it explicitly.
            WorkManager.getInstance(applicationContext).cancelUniqueWork(WORK_NAME).result.get(10, TimeUnit.SECONDS)
            return Result.success()
        }
        return try {
            val api = ApiClient(store)
            val now = Instant.now()
            val rows = api.readAll(
                "taj.crm",
                "notifications",
                500,
                JSONObject()
                    .put("recipient_id", session.userId)
                    .put("is_read", false)
                    .put("is_dismissed", false)
            )
            val runtimeGranted = Build.VERSION.SDK_INT < 33 ||
                ContextCompat.checkSelfPermission(applicationContext, Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED
            val appEnabled = NotificationManagerCompat.from(applicationContext).areNotificationsEnabled()
            if (runtimeGranted && appEnabled) createChannel()
            val channelEnabled = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val manager = applicationContext.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                manager.getNotificationChannel(CHANNEL_ID)?.importance != NotificationManager.IMPORTANCE_NONE
            } else true
            val canNotify = runtimeGranted && appEnabled && channelEnabled
            if (canNotify) {
                for (index in 0 until rows.length()) {
                    val row = rows.optJSONObject(index) ?: continue
                    val scheduledAt = row.optString("scheduled_at")
                    if (scheduledAt.isNotBlank() && runCatching { Instant.parse(scheduledAt).isAfter(now) }.getOrDefault(true)) continue
                    val id = row.optString("id")
                    if (id.isBlank() || store.hasSeenNotification(session.userId, id)) continue
                    val recordType = row.optString("record_type")
                    val recordId = row.optString("record_id")
                    val openModule = when {
                        recordType.contains("mission", ignoreCase = true) -> "taj.missions"
                        recordType.contains("follow", ignoreCase = true) -> "taj.actions"
                        else -> "taj.crm"
                    }
                    showNotification(
                        id = id,
                        title = row.optString("title").ifBlank { "یادآور TAJ" },
                        body = row.optString("body").ifBlank { "یک پیگیری برای بررسی وجود دارد." },
                        openModule = openModule,
                        recordType = recordType,
                        recordId = recordId
                    )
                    store.markSeenNotification(session.userId, id)
                }
            }
            Result.success()
        } catch (_: Exception) {
            Result.retry()
        }
    }

    private fun createChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager = applicationContext.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL_ID, "یادآورهای TAJ", NotificationManager.IMPORTANCE_DEFAULT).apply {
                    description = "یادآور پیگیری‌ها و مأموریت‌های TAJ"
                }
            )
        }
    }

    private fun showNotification(id: String, title: String, body: String, openModule: String, recordType: String, recordId: String) {
        val intent = applicationContext.packageManager.getLaunchIntentForPackage(applicationContext.packageName)?.apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            putExtra("open_module", openModule)
            putExtra("record_type", recordType)
            putExtra("record_id", recordId)
        }
        val pendingIntent = intent?.let {
            PendingIntent.getActivity(
                applicationContext,
                id.hashCode(),
                it,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }
        val notification = NotificationCompat.Builder(applicationContext, CHANNEL_ID)
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setAutoCancel(true)
            .setContentIntent(pendingIntent)
            .build()
        NotificationManagerCompat.from(applicationContext).notify(id.hashCode(), notification)
    }

    companion object {
        private const val CHANNEL_ID = "alfa_dragon_taj_reminders"
        private const val WORK_NAME = "alfa-dragon-native-background-sync"

        suspend fun schedule(context: Context): Boolean = withContext(Dispatchers.IO) {
            val manager = WorkManager.getInstance(context)
            val constraints = Constraints.Builder()
                .setRequiredNetworkType(NetworkType.CONNECTED)
                .build()
            val request = PeriodicWorkRequestBuilder<BackgroundSyncWorker>(15, TimeUnit.MINUTES)
                .setConstraints(constraints)
                .build()
            manager.enqueueUniquePeriodicWork(
                WORK_NAME,
                ExistingPeriodicWorkPolicy.UPDATE,
                request
            ).result.get(15, TimeUnit.SECONDS)
            val states = manager.getWorkInfosForUniqueWork(WORK_NAME).get(15, TimeUnit.SECONDS)
            states.any { it.state == androidx.work.WorkInfo.State.ENQUEUED ||
                it.state == androidx.work.WorkInfo.State.RUNNING ||
                it.state == androidx.work.WorkInfo.State.BLOCKED }
        }

        fun cancel(context: Context) {
            WorkManager.getInstance(context).cancelUniqueWork(WORK_NAME)
        }
    }
}
