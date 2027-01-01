package com.alfadragon.app

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.RectF
import androidx.compose.foundation.Image
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import com.caverock.androidsvg.SVG

internal val NATIVE_ARTWORK_ASSETS = listOf(
    "login-future.svg", "taj.svg", "alfa.svg", "growth.svg", "smart.svg",
    "crm.svg", "history.svg", "newvisit.svg", "products.svg", "sales.svg",
    "missions.svg", "actions.svg", "reports.svg", "accounts.svg",
    "opportunities.svg", "requirements.svg", "evidence.svg", "suppliers.svg",
    "quotes.svg", "proposals.svg", "followups.svg", "analytics.svg",
    "health.svg", "fitness.svg", "routine.svg", "finance.svg", "learning.svg",
    "habits.svg", "overview.svg", "cross_analysis.svg", "risks.svg",
    "priorities.svg", "default.svg"
)

internal fun loadNativeArtworkBitmap(context: Context, assetName: String): ImageBitmap? = runCatching {
    val (width, height) = if (assetName == "login-future.svg") 1200 to 760 else 640 to 420
    val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
    val canvas = Canvas(bitmap)
    context.assets.open(assetName).use { stream ->
        val svg = SVG.getFromInputStream(stream)
        svg.setDocumentWidth(width.toFloat())
        svg.setDocumentHeight(height.toFloat())
        svg.renderToCanvas(canvas, RectF(0f, 0f, width.toFloat(), height.toFloat()))
    }
    bitmap.asImageBitmap()
}.getOrNull()

@Composable
internal fun NativeArtwork(
    assetName: String,
    modifier: Modifier = Modifier,
    contentScale: ContentScale = ContentScale.Crop
) {
    val context = LocalContext.current
    val bitmap = remember(context, assetName) { loadNativeArtworkBitmap(context, assetName) }
    if (bitmap != null) {
        Image(
            bitmap = bitmap,
            contentDescription = null,
            modifier = modifier,
            contentScale = contentScale
        )
    }
}
