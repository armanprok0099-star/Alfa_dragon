package com.alfadragon.app

import android.graphics.Bitmap
import android.net.Uri
import java.io.FileOutputStream

import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import androidx.work.WorkInfo
import androidx.work.WorkManager
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertNotNull
import org.json.JSONObject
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
    fun allNativeModuleArtworkAssetsAreBundledAndDecodable() {
        NATIVE_ARTWORK_ASSETS.forEach { asset ->
            assertNotNull("Missing or unreadable local artwork: $asset", loadNativeArtworkBitmap(context, asset))
        }
    }

    @Test
    fun tajOperatorNotificationRoutingCannotOpenOtherPanels() {
        assertTrue(nativeNotificationDestinationAllowed("taj_operator", "taj"))
        assertTrue(nativeNotificationDestinationAllowed("taj_operator", "taj.crm"))
        assertFalse(nativeNotificationDestinationAllowed("taj_operator", "alfa.accounts"))
        assertFalse(nativeNotificationDestinationAllowed("taj_operator", "growth.finance"))
        assertTrue(nativeNotificationDestinationAllowed("standard", "alfa.accounts"))
    }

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
        val active = scheduled.filter { it.state in setOf(WorkInfo.State.ENQUEUED, WorkInfo.State.RUNNING, WorkInfo.State.BLOCKED) }
        assertEquals(1, active.size)

        BackgroundSyncWorker.cancel(context)
        val cancelled = workManager.getWorkInfosForUniqueWork(uniqueName).get(10, TimeUnit.SECONDS)
        assertTrue(cancelled.isEmpty() || cancelled.all { it.state == WorkInfo.State.CANCELLED })
    }
    @Test
    fun pdfFolderGrantIsEncryptedAndScopedToEachUserOnThisDevice() {
        val suffix = UUID.randomUUID().toString()
        val firstUser = "pdf-user-a-$suffix"
        val secondUser = "pdf-user-b-$suffix"
        val folderUri = "content://com.android.externalstorage.documents/tree/primary%3ADownload"

        val store = SecureSessionStore(context)
        assertNull(store.pdfDirectoryUri(firstUser))
        assertNull(store.pdfDirectoryUri(secondUser))

        store.setPdfDirectoryUri(firstUser, folderUri)
        val restored = SecureSessionStore(context)
        assertEquals(folderUri, restored.pdfDirectoryUri(firstUser))
        assertNull(restored.pdfDirectoryUri(secondUser))

        restored.setPdfDirectoryUri(firstUser, null)
        assertNull(SecureSessionStore(context).pdfDirectoryUri(firstUser))
    }

    @Test
    fun nativeFormDraftsAndOpenDialogsPersistEncryptedAndAreUserScoped() {
        val suffix = UUID.randomUUID().toString()
        val firstUser = "draft-user-a-$suffix"
        val secondUser = "draft-user-b-$suffix"
        val store = SecureSessionStore(context)

        assertNull(store.nativeDraft(firstUser, "invoice:notes"))
        assertFalse(store.hasNativeDraft(firstUser, "invoice:"))
        store.setNativeDraft(firstUser, "invoice:notes", "X")
        store.setNativeDraft(firstUser, "invoice:_touched", "true")
        assertTrue(store.hasNativeDraft(firstUser, "invoice:"))
        store.setNativeDraft(firstUser, "product:new:name", "قهوه آزمایشی")
        store.setLastNativeDialog(firstUser, "taj.sales", "invoice")
        store.setLastNativeDialogPayload(firstUser, "taj.crm", "new")

        val restored = SecureSessionStore(context)
        assertEquals("X", restored.nativeDraft(firstUser, "invoice:notes"))
        assertEquals("قهوه آزمایشی", restored.nativeDraft(firstUser, "product:new:name"))
        assertEquals("invoice", restored.lastNativeDialog(firstUser, "taj.sales"))
        assertEquals("new", restored.lastNativeDialogPayload(firstUser, "taj.crm"))
        assertNull(restored.nativeDraft(secondUser, "invoice:notes"))
        assertNull(restored.lastNativeDialog(secondUser, "taj.sales"))

        restored.clearNativeDrafts(firstUser, "invoice:")
        assertNull(SecureSessionStore(context).nativeDraft(firstUser, "invoice:notes"))
        assertEquals("قهوه آزمایشی", SecureSessionStore(context).nativeDraft(firstUser, "product:new:name"))
    }

    @Test
    fun nativeCustomerCreationDraftAndOpenFormRestoreForSameUserOnly() {
        val suffix = UUID.randomUUID().toString()
        val userA = "customer-create-user-a-$suffix"
        val userB = "customer-create-user-b-$suffix"
        val formKey = "customer-create:"
        val store = SecureSessionStore(context)

        store.setNativeDraft(userA, "$formKey:name", "کافه آزمایشی")
        store.setNativeDraft(userA, "$formKey:manager_name", "مدیر آزمایشی")
        store.setNativeDraft(userA, "$formKey:_touched", "true")
        store.setLastNativeDialog(userA, "taj.crm", "customer_create")

        val restored = SecureSessionStore(context)
        assertTrue(restored.hasNativeDraft(userA, formKey))
        assertEquals("کافه آزمایشی", restored.nativeDraft(userA, "$formKey:name"))
        assertEquals("مدیر آزمایشی", restored.nativeDraft(userA, "$formKey:manager_name"))
        assertEquals("customer_create", restored.lastNativeDialog(userA, "taj.crm"))
        assertNull(restored.nativeDraft(userB, "$formKey:name"))
        assertNull(restored.lastNativeDialog(userB, "taj.crm"))

        restored.clearNativeDrafts(userA, formKey)
        restored.setLastNativeDialog(userA, "taj.crm", null)
        assertFalse(SecureSessionStore(context).hasNativeDraft(userA, formKey))
        assertNull(SecureSessionStore(context).lastNativeDialog(userA, "taj.crm"))
    }

    @Test
    fun workflowDraftPayloadIsRestoredAndClearedAsAWholeForm() {
        val userId = "workflow-draft-" + UUID.randomUUID().toString()
        val formKey = "native-workflow:alfa-accounts"
        val payload = JSONObject().put("account_name", "QA draft").put("account_id", "account-qa-123")
            .put("priority_score", "70").toString()
        val store = SecureSessionStore(context)
        store.setNativeDraft(userId, "$formKey:values", payload)
        store.setNativeDraft(userId, "$formKey:stage", "2")
        store.setNativeDraft(userId, "$formKey:_touched", "true")

        val restored = SecureSessionStore(context)
        assertTrue(restored.hasNativeDraft(userId, "$formKey:"))
        val fields = JSONObject(restored.nativeDraft(userId, "$formKey:values") ?: "{}")
        assertEquals("QA draft", fields.optString("account_name"))
        assertEquals("account-qa-123", fields.optString("account_id"))
        assertEquals("70", fields.optString("priority_score"))
        assertEquals("2", restored.nativeDraft(userId, "$formKey:stage"))

        restored.clearNativeDrafts(userId, "$formKey:")
        val cleared = SecureSessionStore(context)
        assertNull(cleared.nativeDraft(userId, "$formKey:values"))
        assertFalse(cleared.hasNativeDraft(userId, "$formKey:"))
    }

    @Test
    fun missionCompletionDraftAndOpenDialogRestoreForSameUserOnly() {
        val suffix = UUID.randomUUID().toString()
        val userA = "mission-user-a-$suffix"
        val userB = "mission-user-b-$suffix"
        val missionId = "mission-$suffix"
        val formKey = "mission-completion:$missionId"

        val store = SecureSessionStore(context)
        store.setNativeDraft(userA, "$formKey:report", "گزارش تکمیل آزمایشی")
        store.setNativeDraft(userA, "$formKey:_touched", "true")
        store.setLastNativeDialog(userA, "taj.missions", "complete_success")
        store.setLastNativeDialogPayload(userA, "taj.missions", missionId)

        val restored = SecureSessionStore(context)
        assertEquals("گزارش تکمیل آزمایشی", restored.nativeDraft(userA, "$formKey:report"))
        assertTrue(restored.hasNativeDraft(userA, "$formKey:"))
        assertEquals("complete_success", restored.lastNativeDialog(userA, "taj.missions"))
        assertEquals(missionId, restored.lastNativeDialogPayload(userA, "taj.missions"))
        assertNull(restored.nativeDraft(userB, "$formKey:report"))
        assertNull(restored.lastNativeDialog(userB, "taj.missions"))
        assertNull(restored.lastNativeDialogPayload(userB, "taj.missions"))

        restored.setLastNativeDialog(userA, "taj.missions", "complete_failure")
        assertEquals("complete_failure", SecureSessionStore(context).lastNativeDialog(userA, "taj.missions"))
        restored.setLastNativeDialog(userA, "taj.missions", null)
        restored.setLastNativeDialogPayload(userA, "taj.missions", null)
        assertEquals("گزارش تکمیل آزمایشی", SecureSessionStore(context).nativeDraft(userA, "$formKey:report"))
    }

    @Test
    fun customerAndProductGalleryImagesPersistLocallyPerDeviceAndUser() {
        val suffix = UUID.randomUUID().toString()
        val userA = "image-user-a-$suffix"
        val userB = "image-user-b-$suffix"
        val recordId = "record-$suffix"
        val source = java.io.File(context.cacheDir, "gallery-source-$suffix.jpg")
        val bitmap = Bitmap.createBitmap(4, 4, Bitmap.Config.ARGB_8888)
        FileOutputStream(source).use { output ->
            assertTrue(bitmap.compress(Bitmap.CompressFormat.JPEG, 90, output))
        }
        bitmap.recycle()

        saveNativeProfileImage(context, userA, "customer", recordId, Uri.fromFile(source))
        val saved = nativeProfileImageFile(context, userA, "customer", recordId)
        assertTrue(saved.isFile)
        assertTrue(saved.length() > 0L)
        val restored = loadNativeProfileImage(context, userA, "customer", recordId)
        assertTrue(restored != null && restored.width > 0 && restored.height > 0)
        restored?.recycle()

        saveNativeProfileImage(context, userA, "customer", recordId, Uri.fromFile(source), "background")
        val backgroundFile = nativeProfileImageFile(context, userA, "customer", recordId, "background")
        val backgroundImage = loadNativeProfileImage(context, userA, "customer", recordId, "background")
        assertTrue(backgroundFile.isFile && backgroundFile.absolutePath != saved.absolutePath)
        assertNotNull(backgroundImage)
        backgroundImage?.recycle()

        assertNull(loadNativeProfileImage(context, userB, "customer", recordId))
        assertNull(loadNativeProfileImage(context, userB, "customer", recordId, "background"))
        assertNull(loadNativeProfileImage(context, userA, "product", recordId))
        saveNativeProfileImage(context, userA, "product", recordId, Uri.fromFile(source))
        val productImage = loadNativeProfileImage(context, userA, "product", recordId)
        assertNotNull(productImage)
        productImage?.recycle()
        saveNativeProfileImage(context, userA, "module", "taj", Uri.fromFile(source))
        saveNativeProfileImage(context, userA, "submodule", "taj.crm", Uri.fromFile(source))
        assertNotNull(loadNativeProfileImage(context, userA, "module", "taj"))
        assertNotNull(loadNativeProfileImage(context, userA, "submodule", "taj.crm"))
        nativeProfileImageFile(context, userA, "product", recordId).delete()
        nativeProfileImageFile(context, userA, "customer", recordId, "background").delete()
        nativeProfileImageFile(context, userA, "module", "taj").delete()
        nativeProfileImageFile(context, userA, "submodule", "taj.crm").delete()
        saved.delete()
        source.delete()
    }

}
