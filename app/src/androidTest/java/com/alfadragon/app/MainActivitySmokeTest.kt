package com.alfadragon.app

import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onNodeWithText
import androidx.test.ext.junit.runners.AndroidJUnit4
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith

@RunWith(AndroidJUnit4::class)
class MainActivitySmokeTest {
    @get:Rule
    val composeRule = createAndroidComposeRule<MainActivity>()

    @Test
    fun freshInstallShowsNativeLoginScreen() {
        composeRule.onNodeWithText("ورود امن به سامانه ALFA DRAGON").assertIsDisplayed()
        composeRule.onNodeWithText("TAJ  •  ALFA  •  GROWTH  •  SMART").assertIsDisplayed()
        composeRule.onNodeWithText("ایمیل حساب").assertIsDisplayed()
        composeRule.onNodeWithText("رمز اختصاصی").assertIsDisplayed()
        composeRule.onNodeWithText("ارسال مجیک‌لینک").assertIsDisplayed()
        composeRule.onNodeWithText("ورود با رمز اختصاصی").assertIsDisplayed()
    }

}
