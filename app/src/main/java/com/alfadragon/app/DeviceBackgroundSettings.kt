package com.alfadragon.app

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.provider.Settings

/**
 * Opens the closest supported Android settings destination for a specific app setting.
 * OEM-specific screens are attempted first only when the device exposes them; otherwise
 * the flow safely falls back to the app's own system settings page.
 */
object DeviceBackgroundSettings {
    fun open(context: Context, target: String) {
        val packageName = context.packageName
        val appDetails = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName"))
        val candidates = when (target) {
            "notifications" -> listOf(
                Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                    .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                    .putExtra("app_package", packageName),
                appDetails
            )
            "battery" -> listOf(
                Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS),
                appDetails
            )
            "background" -> listOf(
                Intent("android.settings.APP_BATTERY_SETTINGS")
                    .setData(Uri.parse("package:$packageName"))
                    .putExtra("android.provider.extra.APP_PACKAGE", packageName),
                Intent().setClassName(
                    "com.miui.securitycenter",
                    "com.miui.permcenter.autostart.AutoStartManagementActivity"
                ),
                Intent("miui.intent.action.OP_AUTO_START").putExtra("package_name", packageName),
                appDetails
            )
            else -> listOf(appDetails)
        }
        val intent = candidates.firstOrNull { candidate ->
            candidate.resolveActivity(context.packageManager) != null
        } ?: appDetails
        runCatching { context.startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)) }
            .onFailure { context.startActivity(appDetails.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)) }
    }
}
