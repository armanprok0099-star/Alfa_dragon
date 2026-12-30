package com.alfadragon.app

import androidx.compose.runtime.mutableStateOf
import androidx.compose.ui.test.assertIsNotEnabled
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.test.ext.junit.runners.AndroidJUnit4
import org.junit.Assert.assertEquals
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith

@RunWith(AndroidJUnit4::class)
class NativeCustomerStatusButtonsTest {
    @get:Rule
    val composeRule = createComposeRule()

    @Test
    fun readOnlyUsersSeeStatusIndicatorsButCannotOpenTheEditor() {
        val requestedStatus = mutableStateOf("")

        composeRule.setContent {
            NativeCustomerStatusButtons(selectedKey = "active", enabled = false) {
                requestedStatus.value = it
            }
        }

        val semiActive = composeRule.onNodeWithText("نیمه‌فعال")
        semiActive.assertIsNotEnabled()
        semiActive.performClick()
        composeRule.runOnIdle { assertEquals("", requestedStatus.value) }
    }

    @Test
    fun eachCustomerStatusButtonOpensTheEditorWithTheMatchingDatabaseValue() {
        val requestedStatus = mutableStateOf("")

        composeRule.setContent {
            NativeCustomerStatusButtons(selectedKey = "active") {
                requestedStatus.value = it
            }
        }

        composeRule.onNodeWithText("فعال").performClick()
        composeRule.runOnIdle { assertEquals("active", requestedStatus.value) }

        composeRule.onNodeWithText("نیمه‌فعال").performClick()
        composeRule.runOnIdle { assertEquals("negotiation", requestedStatus.value) }

        composeRule.onNodeWithText("غیرفعال").performClick()
        composeRule.runOnIdle { assertEquals("temporarily_paused", requestedStatus.value) }
    }
}
