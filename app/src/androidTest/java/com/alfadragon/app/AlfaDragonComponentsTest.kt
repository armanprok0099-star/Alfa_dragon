package com.alfadragon.app

import androidx.compose.runtime.mutableStateOf
import androidx.compose.ui.test.assertIsDisplayed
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
class AlfaDragonComponentsTest {
    @get:Rule
    val composeRule = createComposeRule()

    @Test
    fun primaryButtonInvokesItsActionAndDisabledButtonDoesNot() {
        val clicks = mutableStateOf(0)
        composeRule.setContent {
            androidx.compose.foundation.layout.Column {
                AlfaDragonPrimaryButton(label = "ثبت آزمایشی", onClick = { clicks.value++ })
                AlfaDragonPrimaryButton(label = "غیرفعال", onClick = { clicks.value += 10 }, enabled = false)
            }
        }

        composeRule.onNodeWithText("ثبت آزمایشی").assertIsDisplayed().performClick()
        composeRule.onNodeWithText("غیرفعال").assertIsNotEnabled().performClick()
        composeRule.runOnIdle { assertEquals(1, clicks.value) }
    }

    @Test
    fun actionCardOpensOnlyItsOwnAction() {
        val opened = mutableStateOf(false)
        composeRule.setContent {
            AlfaDragonActionCard(
                title = "پرونده مشتری",
                subtitle = "نمایش اطلاعات مشتری",
                onClick = { opened.value = true }
            )
        }

        composeRule.onNodeWithText("پرونده مشتری").assertIsDisplayed().performClick()
        composeRule.runOnIdle { assertEquals(true, opened.value) }
    }

    @Test
    fun confirmationDialogSeparatesConfirmAndDismissActions() {
        val confirmed = mutableStateOf(false)
        val dismissed = mutableStateOf(false)
        composeRule.setContent {
            AlfaDragonConfirmDialog(
                title = "تأیید نهایی",
                message = "پیش‌نمایش آماده است.",
                confirmLabel = "تأیید",
                onConfirm = { confirmed.value = true },
                onDismiss = { dismissed.value = true }
            )
        }

        composeRule.onNodeWithText("تأیید نهایی").assertIsDisplayed()
        composeRule.onNodeWithText("تأیید").performClick()
        composeRule.runOnIdle {
            assertEquals(true, confirmed.value)
            assertEquals(false, dismissed.value)
        }
    }
}
