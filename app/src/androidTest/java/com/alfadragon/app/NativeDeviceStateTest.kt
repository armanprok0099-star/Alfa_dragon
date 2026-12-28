package com.alfadragon.app

import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import androidx.work.WorkInfo
import androidx.work.WorkManager
import kotlinx.coroutines.runBlocking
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

        store.setLastModule(firstUser, "taj.crm")
        val restoredStore = SecureSessionStore(context)
        assertTrue(restoredStore.setupCompleted(firstUser))
        assertTrue(restoredStore.backgroundConsent(firstUser))
        assertEquals("taj.crm", restoredStore.lastModule(firstUser))
        assertFalse(restoredStore.setupCompleted(secondUser))
        assertFalse(restoredStore.backgroundConsent(secondUser))
        assertEquals("taj", restoredStore.lastModule(secondUser))
    }

    @Test
    fun deviceIdentityIsStableAndBackgroundWorkerCanBeScheduledAndCancelled() = runBlocking {
        val firstIdentity = SecureSessionStore(context).deviceIdentity()
        val secondIdentity = SecureSessionStore(context).deviceIdentity()
        assertEquals(firstIdentity, secondIdentity)

        // Read actual Android restriction state; do not assume permissions are granted.
        DeviceBackgroundState.isBackgroundRestricted(context)
        DeviceBackgroundState.isIgnoringBatteryOptimizations(context)

        val workManager = WorkManager.getInstance(context)
        val uniqueName = "alfa-dragon-native-background-sync"
        workManager.cancelUniqueWork(uniqueName).result.get(10, TimeUnit.SECONDS)
        assertTrue("WorkManager did not confirm an enqueued periodic request", BackgroundSyncWorker.schedule(context))

        val scheduled = workManager.getWorkInfosForUniqueWork(uniqueName).get(10, TimeUnit.SECONDS)
        assertEquals(1, scheduled.size)
        assertTrue(scheduled.single().state == WorkInfo.State.ENQUEUED ||
            scheduled.single().state == WorkInfo.State.RUNNING)

        BackgroundSyncWorker.cancel(context)
        val cancelled = workManager.getWorkInfosForUniqueWork(uniqueName).get(10, TimeUnit.SECONDS)
        assertTrue(cancelled.isEmpty() || cancelled.all { it.state == WorkInfo.State.CANCELLED })
    }
}
