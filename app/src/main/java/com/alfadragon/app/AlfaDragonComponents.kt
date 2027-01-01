package com.alfadragon.app

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

/** Reusable primary action. Keep business-specific actions outside this visual atom. */
@Composable
internal fun AlfaDragonPrimaryButton(
    label: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true
) {
    Button(
        onClick = onClick,
        modifier = modifier,
        enabled = enabled,
        shape = RoundedCornerShape(AlfaDragonTokens.Shape.Medium),
        colors = ButtonDefaults.buttonColors(
            containerColor = AlfaDragonTokens.Color.BrandSky,
            contentColor = AlfaDragonTokens.Color.TextPrimary,
            disabledContainerColor = AlfaDragonTokens.Color.DisabledSurface,
            disabledContentColor = AlfaDragonTokens.Color.DisabledText
        )
    ) {
        Text(label, fontWeight = FontWeight.SemiBold)
    }
}

/** Reusable secondary/outlined action. */
@Composable
internal fun AlfaDragonOutlinedButton(
    label: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true
) {
    OutlinedButton(
        onClick = onClick,
        modifier = modifier,
        enabled = enabled,
        shape = RoundedCornerShape(AlfaDragonTokens.Shape.Medium)
    ) {
        Text(label, color = if (enabled) AlfaDragonTokens.Color.TextPrimary else AlfaDragonTokens.Color.DisabledText)
    }
}

/** Compact rectangular card for module, workflow or record entry points. */
@Composable
internal fun AlfaDragonActionCard(
    title: String,
    subtitle: String? = null,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    selected: Boolean = false,
    enabled: Boolean = true
) {
    Card(
        onClick = onClick,
        modifier = modifier,
        enabled = enabled,
        shape = RoundedCornerShape(AlfaDragonTokens.Shape.Large),
        colors = CardDefaults.cardColors(
            containerColor = if (selected) AlfaDragonTokens.Color.SurfaceSoft else AlfaDragonTokens.Color.Surface,
            contentColor = AlfaDragonTokens.Color.TextPrimary,
            disabledContainerColor = AlfaDragonTokens.Color.DisabledSurface,
            disabledContentColor = AlfaDragonTokens.Color.DisabledText
        ),
        border = androidx.compose.foundation.BorderStroke(
            width = if (selected) 1.5.dp else 1.dp,
            color = if (selected) AlfaDragonTokens.Color.BrandSky else AlfaDragonTokens.Color.Silver
        ),
        elevation = CardDefaults.cardElevation(defaultElevation = if (selected) 3.dp else 1.dp)
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(AlfaDragonTokens.Space.X16),
            verticalArrangement = Arrangement.spacedBy(AlfaDragonTokens.Space.X4)
        ) {
            Text(title, fontWeight = FontWeight.Bold, fontSize = 15.sp)
            if (!subtitle.isNullOrBlank()) {
                Text(subtitle, color = AlfaDragonTokens.Color.TextSecondary, fontSize = 12.sp)
            }
        }
    }
}

/** Status label; caller supplies a status that came from the relevant domain model. */
@Composable
internal fun AlfaDragonStatusPill(
    label: String,
    color: Color,
    modifier: Modifier = Modifier
) {
    Surface(
        modifier = modifier,
        color = color.copy(alpha = 0.16f),
        contentColor = AlfaDragonTokens.Color.TextPrimary,
        shape = RoundedCornerShape(50)
    ) {
        Text(
            text = label,
            modifier = Modifier.padding(horizontal = 10.dp, vertical = 5.dp),
            fontSize = 11.sp,
            fontWeight = FontWeight.SemiBold
        )
    }
}

/** Consistent section heading for specialist panels. */
@Composable
internal fun AlfaDragonSectionHeader(
    title: String,
    subtitle: String? = null,
    modifier: Modifier = Modifier
) {
    Column(modifier = modifier, verticalArrangement = Arrangement.spacedBy(AlfaDragonTokens.Space.X4)) {
        Text(title, color = AlfaDragonTokens.Color.TextPrimary, fontSize = 18.sp, fontWeight = FontWeight.Bold)
        if (!subtitle.isNullOrBlank()) {
            Text(subtitle, color = AlfaDragonTokens.Color.TextSecondary, fontSize = 12.sp)
        }
    }
}

/** Reusable input shell; validation and persistence stay with the owning workflow. */
@Composable
internal fun AlfaDragonTextField(
    value: String,
    onValueChange: (String) -> Unit,
    label: String,
    modifier: Modifier = Modifier,
    supportingText: String? = null,
    isError: Boolean = false,
    singleLine: Boolean = true,
    enabled: Boolean = true
) {
    OutlinedTextField(
        value = value,
        onValueChange = onValueChange,
        modifier = modifier.fillMaxWidth(),
        label = { Text(label) },
        supportingText = if (supportingText.isNullOrBlank()) null else ({ Text(supportingText) }),
        isError = isError,
        singleLine = singleLine,
        enabled = enabled,
        shape = RoundedCornerShape(AlfaDragonTokens.Shape.Medium)
    )
}

/** Confirmation UI only. It must be invoked after the workflow has prepared its preview. */
@Composable
internal fun AlfaDragonConfirmDialog(
    title: String,
    message: String,
    confirmLabel: String,
    onConfirm: () -> Unit,
    onDismiss: () -> Unit,
    dismissLabel: String = "بازگشت"
) {
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(title, fontWeight = FontWeight.Bold) },
        text = { Text(message) },
        confirmButton = {
            TextButton(onClick = onConfirm) { Text(confirmLabel) }
        },
        dismissButton = {
            TextButton(onClick = onDismiss) { Text(dismissLabel) }
        },
        shape = RoundedCornerShape(AlfaDragonTokens.Shape.Dialog),
        containerColor = AlfaDragonTokens.Color.Surface
    )
}
