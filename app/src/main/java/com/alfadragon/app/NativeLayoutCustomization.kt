package com.alfadragon.app

import android.content.Context
import androidx.compose.foundation.gestures.detectDragGestures
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.width
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.unit.dp

internal data class NativeLayoutSpec(
    val widthDp: Float = 0f,
    val heightDp: Float = 0f,
    val offsetXDp: Float = 0f,
    val offsetYDp: Float = 0f
)

private fun readNativeLayoutSpec(context: Context, key: String): NativeLayoutSpec {
    val prefs = context.getSharedPreferences("alfa_dragon_native_layout_v1", Context.MODE_PRIVATE)
    return NativeLayoutSpec(
        widthDp = prefs.getFloat("$key.width", 0f),
        heightDp = prefs.getFloat("$key.height", 0f),
        offsetXDp = prefs.getFloat("$key.x", 0f),
        offsetYDp = prefs.getFloat("$key.y", 0f)
    )
}

@Composable
internal fun nativeLayoutModifier(
    context: Context,
    key: String,
    revision: Int,
    editMode: Boolean,
    defaultWidthDp: Float = 0f,
    defaultHeightDp: Float = 0f
): Modifier {
    val prefs = remember(context) { context.getSharedPreferences("alfa_dragon_native_layout_v1", Context.MODE_PRIVATE) }
    val density = LocalDensity.current
    var spec by remember(key, revision) { mutableStateOf(readNativeLayoutSpec(context, key)) }
    LaunchedEffect(key, revision) { spec = readNativeLayoutSpec(context, key) }

    val dragModifier = if (editMode) {
        Modifier.pointerInput(key, revision, editMode) {
            var dragX = with(density) { spec.offsetXDp.dp.toPx() }
            var dragY = with(density) { spec.offsetYDp.dp.toPx() }
            val maxOffset = with(density) { 72.dp.toPx() }
            detectDragGestures(
                onDragEnd = {
                    val xDp = with(density) { dragX.toDp().value }
                    val yDp = with(density) { dragY.toDp().value }
                    prefs.edit().putFloat("$key.x", xDp).putFloat("$key.y", yDp).apply()
                }
            ) { change, amount ->
                change.consume()
                dragX = (dragX + amount.x).coerceIn(-maxOffset, maxOffset)
                dragY = (dragY + amount.y).coerceIn(-maxOffset, maxOffset)
                spec = spec.copy(
                    offsetXDp = with(density) { dragX.toDp().value },
                    offsetYDp = with(density) { dragY.toDp().value }
                )
            }
        }
    } else Modifier

    val resolvedWidth = if (spec.widthDp > 0f) spec.widthDp else defaultWidthDp
    val resolvedHeight = if (spec.heightDp > 0f) spec.heightDp else defaultHeightDp
    return Modifier
        .then(if (resolvedWidth > 0f) Modifier.width(resolvedWidth.dp) else Modifier)
        .then(if (resolvedHeight > 0f) Modifier.height(resolvedHeight.dp) else Modifier)
        .offset(x = spec.offsetXDp.dp, y = spec.offsetYDp.dp)
        .then(dragModifier)
}
