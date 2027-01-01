package com.alfadragon.app

import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithText
import androidx.test.ext.junit.runners.AndroidJUnit4
import org.json.JSONObject
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith

@RunWith(AndroidJUnit4::class)
class NativeTajGlassPanelsTest {
    @get:Rule
    val composeRule = createComposeRule()

    @Test
    fun historyAnalyticsPanelRendersItsCoreSections() {
        val reports = listOf(
            JSONObject()
                .put("id", "report-test-1")
                .put("visit_date", "2027-01-02")
                .put("territory_name_snapshot", "محدوده آزمایشی")
                .put("cafe_name_snapshot", "کافه آزمایشی")
                .put("manager_name_snapshot", "مدیر آزمایشی")
                .put("phone_snapshot", "09120000000")
                .put("report_text", "گزارش آزمایشی")
        )
        composeRule.setContent {
            NativeTajHistoryAnalytics(reports)
        }
        composeRule.onNodeWithText("تاریخچه و تحلیل عملکرد TAJ").assertIsDisplayed()
        composeRule.onNodeWithText("نمودار روند فعالیت").assertIsDisplayed()
        composeRule.onNodeWithText("مقایسه محدوده‌ها").assertIsDisplayed()
        composeRule.onNodeWithText("کافه آزمایشی").assertIsDisplayed()
    }

    @Test
    fun followupCommandCenterRendersOperationalViews() {
        val followups = listOf(
            JSONObject()
                .put("id", "followup-test-1")
                .put("cafe_id", "cafe-test-1")
                .put("title", "تماس آزمایشی")
                .put("details", "پیگیری آزمایشی")
                .put("due_at", "2027-01-03T08:00:00Z")
                .put("status", "open")
        )
        val cafes = listOf(
            JSONObject()
                .put("id", "cafe-test-1")
                .put("name", "کافه پیگیری آزمایشی")
                .put("phone", "09120000000")
                .put("area", "محدوده آزمایشی")
        )
        composeRule.setContent {
            NativeTajFollowupCommandCenter(
                followups = followups,
                cafes = cafes,
                onOpenMissions = {},
                onOpen = {}
            )
        }
        composeRule.onNodeWithText("مرکز فرماندهی پیگیری‌ها").assertIsDisplayed()
        composeRule.onNodeWithText("خط زمانی و کارت فرصت مشتری").assertIsDisplayed()
        composeRule.onNodeWithText("تخته اولویت‌بندی • Kanban").assertIsDisplayed()
        composeRule.onNodeWithText("کافه پیگیری آزمایشی").assertIsDisplayed()
    }
}
