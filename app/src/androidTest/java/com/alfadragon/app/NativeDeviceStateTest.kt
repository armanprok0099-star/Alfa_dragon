package com.alfadragon.app

import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import androidx.work.NetworkType
import androidx.work.PeriodicWorkInfo
import androidx.work.WorkManager
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import java.util.UUID
import java.util.concurrent.TimeUnit

@RunWith(AndroidJUnit4::class)
class NativeDeviceStateTest {
    private val context
        get() = InstrumentationRegistry.getInstrumentation().targetContext

    @Test
    fun backgroundConsentAndSetupAreScopedToTheSignedInUser() {
        val store = SecureSessionStore(context)
        val suffix = UUID.randomUUID().toString()
        val firstUser = "qa-user-a-$suffix"
        val secondUser = "qa-user-b-$suffix"

        assertFalse(store.backgroundConsent(firstUser))
        assertFalse(store.setupCompleted(firstUser))
        assertFalse(store.backgroundConsent(secondUser))
        assertFalse(store.setupCompleted(secondUser))

        store.setSetupCompleted(firstUser, true)
        store.setBackgroundConsent(firstUser, true)

        assertTrue(store.setupCompleted(firstUser))
        assertTrue(store.backgroundConsent(firstUser))
        assertFalse(store.setupCompleted(secondUser))
        assertFalse(store.backgroundConsent(secondUser))
    }

    @Test
    fun backgroundWorkerUsesFifteenMinuteConnectedPeriodicScheduleAndCanBeCancelled() {
        val workManager = WorkManager.getInstance(context)
        val uniqueName = "alfa-dragon-native-background-sync"

        workManager.cancelUniqueWork(uniqueName).result.get(10, TimeUnit.SECONDS)
        BackgroundSyncWorker.schedule(context)

        val scheduled = workManager.getWorkInfosForUniqueWork(uniqueName).get(10, TimeUnit.SECONDS)
        assertEquals(1, scheduled.size)
        val periodic = scheduled.single() as PeriodicWorkInfo
        assertEquals(TimeUnit.MINUTES.toMillis(15), periodic.repeatInterval)
        assertEquals(NetworkType.CONNECTED, periodic.workSpec.constraints.requiredNetworkType)

        BackgroundSyncWorker.cancel(context)
        val cancelled = workManager.getWorkInfosForUniqueWork(uniqueName).get(10, TimeUnit.SECONDS)
        assertTrue(cancelled.all { it.state == androidx.work.WorkInfo.State.CANCELLED })
    }
}
