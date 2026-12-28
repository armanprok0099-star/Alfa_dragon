package com.alfadragon.app

import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onNodeWithText
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import androidx.work.WorkInfo
import androidx.work.WorkManager
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import java.util.concurrent.TimeUnit
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith

@RunWith(AndroidJUnit4::class)
class MainActivitySmokeTest {
    @get:Rule
    val composeRule = createAndroidComposeRule<MainActivity>()

    @Test
    fun freshInstallShowsNativeLoginScreen() {
        composeRule.onNodeWithText("ورود امن به پنل TAJ").assertIsDisplayed()
        composeRule.onNodeWithText("ایمیل حساب").assertIsDisplayed()
        composeRule.onNodeWithText("رمز اختصاصی").assertIsDisplayed()
    }
    @Test
    fun deviceIdentityIsStableAndWorkManagerSchedulingIsVerified() = runBlocking {
        val context = InstrumentationRegistry.getInstrumentation().targetContext
        val firstIdentity = SecureSessionStore(context).deviceIdentity()
        val secondIdentity = SecureSessionStore(context).deviceIdentity()
        assertEquals(firstIdentity, secondIdentity)

        // These are Android OS queries, not assumed permission grants.
        DeviceBackgroundState.isBackgroundRestricted(context)
        DeviceBackgroundState.isIgnoringBatteryOptimizations(context)

        assertTrue("WorkManager did not confirm an enqueued periodic request", BackgroundSyncWorker.schedule(context))
        val manager = WorkManager.getInstance(context)
        manager.cancelUniqueWork("alfa-dragon-native-background-sync").result.get(10, TimeUnit.SECONDS)
        val states = manager.getWorkInfosForUniqueWork("alfa-dragon-native-background-sync").get(10, TimeUnit.SECONDS)
        assertTrue(states.isEmpty() || states.all { it.state == WorkInfo.State.CANCELLED })
    }

}
