package com.alfadragon.app

import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onNodeWithText
import org.junit.Rule
import org.junit.Test

class MainActivitySmokeTest {
    @get:Rule
    val composeRule = createAndroidComposeRule<MainActivity>()

    @Test
    fun freshInstallShowsNativeLoginScreen() {
        composeRule.onNodeWithText("ورود امن به پنل TAJ").assertIsDisplayed()
        composeRule.onNodeWithText("ایمیل حساب").assertIsDisplayed()
        composeRule.onNodeWithText("رمز اختصاصی").assertIsDisplayed()
    }
}
