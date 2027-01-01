package com.alfadragon.app

import android.content.Context
import androidx.compose.foundation.gestures.detectDragGestures
import androidx.compose.foundation.layout.height
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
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
    val handleColor = LocalNativeFrameColor.current
    var spec by remember(key, revision) { mutableStateOf(readNativeLayoutSpec(context, key)) }
    LaunchedEffect(key, revision) { spec = readNativeLayoutSpec(context, key) }

    val dragModifier = if (editMode) {
        Modifier.pointerInput(key, revision, editMode) {
            var dragMode = "move"
            var dragX = with(density) { spec.offsetXDp.dp.toPx() }
            var dragY = with(density) { spec.offsetYDp.dp.toPx() }
            var widthDp = if (spec.widthDp > 0f) spec.widthDp else with(density) { size.width.toDp().value }
            var heightDp = if (spec.heightDp > 0f) spec.heightDp else with(density) { size.height.toDp().value }
            val maxOffset = with(density) { 72.dp.toPx() }
            val handleSize = with(density) { 30.dp.toPx() }
            detectDragGestures(
                onDragStart = { point ->
                    dragMode = if (point.x >= size.width - handleSize && point.y >= size.height - handleSize) "resize" else "move"
                },
                onDragEnd = {
                    val edit = prefs.edit()
                        .putFloat("$key.x", with(density) { dragX.toDp().value })
                        .putFloat("$key.y", with(density) { dragY.toDp().value })
                    if (dragMode == "resize") {
                        edit.putFloat("$key.width", widthDp.coerceIn(90f, 480f))
                            .putFloat("$key.height", heightDp.coerceIn(70f, 420f))
                    }
                    edit.apply()
                }
            ) { change, amount ->
                change.consume()
                if (dragMode == "resize") {
                    widthDp = (widthDp + with(density) { amount.x.toDp().value }).coerceIn(90f, 480f)
                    heightDp = (heightDp + with(density) { amount.y.toDp().value }).coerceIn(70f, 420f)
                    spec = spec.copy(widthDp = widthDp, heightDp = heightDp)
                } else {
                    dragX = (dragX + amount.x).coerceIn(-maxOffset, maxOffset)
                    dragY = (dragY + amount.y).coerceIn(-maxOffset, maxOffset)
                    spec = spec.copy(
                        offsetXDp = with(density) { dragX.toDp().value },
                        offsetYDp = with(density) { dragY.toDp().value }
                    )
                }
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
        .drawWithContent {
            drawContent()
            if (editMode) {
                val handle = 18.dp.toPx()
                val left = size.width - handle
                val top = size.height - handle
                drawRect(handleColor, topLeft = Offset(left, top), size = Size(handle, handle))
                drawLine(Color.Black, Offset(left + handle * 0.30f, top + handle * 0.72f), Offset(left + handle * 0.72f, top + handle * 0.30f), strokeWidth = 2.dp.toPx())
                drawLine(Color.Black, Offset(left + handle * 0.48f, top + handle * 0.90f), Offset(left + handle * 0.90f, top + handle * 0.48f), strokeWidth = 2.dp.toPx())
            }
        }
}
