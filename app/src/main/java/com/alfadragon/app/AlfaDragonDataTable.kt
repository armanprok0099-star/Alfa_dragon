package com.alfadragon.app

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp

/**
 * Lightweight native table for compact business data.
 *
 * Horizontal scrolling is intentional on phones: columns keep a readable minimum width
 * instead of shrinking until Persian labels and values overlap. Keep this table read-only:
 * domain-specific editing and persistence belong to the owning CRM workflow.
 */
@Composable
internal fun AlfaDragonDataTable(
    headers: List<String>,
    rows: List<List<String>>,
    modifier: Modifier = Modifier,
    columnWidth: Dp = 132.dp,
    emptyMessage: String = "اطلاعاتی برای نمایش وجود ندارد"
) {
    if (headers.isEmpty()) {
        AlfaDragonEmptyState(message = emptyMessage, modifier = modifier)
        return
    }

    val borderColor = AlfaDragonTokens.Color.Silver
    Surface(
        modifier = modifier
            .fillMaxWidth()
            .border(1.dp, borderColor, RoundedCornerShape(AlfaDragonTokens.Shape.Medium)),
        shape = RoundedCornerShape(AlfaDragonTokens.Shape.Medium),
        color = AlfaDragonTokens.Color.Surface
    ) {
        if (rows.isEmpty()) {
            AlfaDragonEmptyState(message = emptyMessage, modifier = Modifier.padding(AlfaDragonTokens.Space.X16))
        } else {
            Column(
                modifier = Modifier
                    .horizontalScroll(rememberScrollState())
                    .padding(1.dp),
                verticalArrangement = Arrangement.spacedBy(1.dp)
            ) {
                Row(modifier = Modifier.background(AlfaDragonTokens.Color.SurfaceSoft)) {
                    headers.forEach { header ->
                        Text(
                            text = header,
                            modifier = Modifier
                                .width(columnWidth)
                                .padding(horizontal = 12.dp, vertical = 12.dp),
                            color = AlfaDragonTokens.Color.TextPrimary,
                            fontWeight = FontWeight.Bold,
                            maxLines = 2,
                            overflow = TextOverflow.Ellipsis
                        )
                    }
                }
                rows.forEachIndexed { index, row ->
                    Row(
                        modifier = Modifier.background(
                            if (index % 2 == 0) AlfaDragonTokens.Color.Surface
                            else AlfaDragonTokens.Color.SurfaceSoft.copy(alpha = 0.55f)
                        )
                    ) {
                        headers.indices.forEach { column ->
                            Text(
                                text = row.getOrNull(column).orEmpty().ifBlank { "—" },
                                modifier = Modifier
                                    .width(columnWidth)
                                    .padding(horizontal = 12.dp, vertical = 11.dp),
                                color = AlfaDragonTokens.Color.TextSecondary,
                                maxLines = 2,
                                overflow = TextOverflow.Ellipsis
                            )
                        }
                    }
                }
            }
        }
    }
}

/** Consistent empty state for tables, search results and specialist panels. */
@Composable
internal fun AlfaDragonEmptyState(
    message: String,
    modifier: Modifier = Modifier
) {
    Surface(
        modifier = modifier.fillMaxWidth(),
        color = AlfaDragonTokens.Color.SurfaceSoft,
        shape = RoundedCornerShape(AlfaDragonTokens.Shape.Medium)
    ) {
        Text(
            text = message,
            modifier = Modifier.padding(AlfaDragonTokens.Space.X16),
            color = AlfaDragonTokens.Color.TextSecondary
        )
    }
}
