package com.alfadragon.app

import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.onAllNodesWithText
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test

class AlfaDragonDataTableTest {
    @get:Rule
    val composeRule = createComposeRule()

    @Test
    fun tableRendersHeadersRowsAndMissingCellFallback() {
        composeRule.setContent {
            AlfaDragonDataTable(
                headers = listOf("نام کافه", "مدیر", "تلفن"),
                rows = listOf(listOf("کافه نمونه", "مدیر نمونه"))
            )
        }

        composeRule.onNodeWithText("نام کافه").assertIsDisplayed()
        composeRule.onNodeWithText("مدیر").assertIsDisplayed()
        composeRule.onNodeWithText("کافه نمونه").assertIsDisplayed()
        composeRule.onNodeWithText("مدیر نمونه").assertIsDisplayed()
        composeRule.runOnIdle { assertTrue(composeRule.onAllNodesWithText("تلفن").fetchSemanticsNodes().isNotEmpty()) }
        composeRule.runOnIdle { assertTrue(composeRule.onAllNodesWithText("—").fetchSemanticsNodes().isNotEmpty()) }
    }

    @Test
    fun emptyTableShowsConfiguredMessage() {
        composeRule.setContent {
            AlfaDragonDataTable(
                headers = listOf("نام", "وضعیت"),
                rows = emptyList(),
                emptyMessage = "موردی پیدا نشد"
            )
        }

        composeRule.onNodeWithText("موردی پیدا نشد").assertIsDisplayed()
    }

    @Test
    fun emptyHeadersShowEmptyStateWithoutTable() {
        composeRule.setContent {
            AlfaDragonDataTable(
                headers = emptyList(),
                rows = listOf(listOf("ignored")),
                emptyMessage = "ستون تعریف نشده"
            )
        }

        composeRule.onNodeWithText("ستون تعریف نشده").assertIsDisplayed()
    }
}
