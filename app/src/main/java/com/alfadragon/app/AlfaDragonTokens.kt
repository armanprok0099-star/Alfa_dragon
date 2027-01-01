package com.alfadragon.app

import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp

/**
 * Shared, native-only design tokens for ALFA DRAGON.
 *
 * These values are grounded in the current Kotlin theme and approved module styling.
 * Module-specific customization (notably TAJ orange) remains separate from the global shell.
 */
internal object AlfaDragonTokens {
    object Color {
        val AppBackground = Color(0xFFFFFFFF)
        val Surface = Color(0xFFFFFFFF)
        val SurfaceSoft = Color(0xFFF1F6F8)
        val TextPrimary = Color(0xFF111111)
        val TextSecondary = Color(0xFF293C43)
        val BrandSky = Color(0xFF65CFF2)
        val BrandSkyLight = Color(0xFFB5E8F7)
        val Silver = Color(0xFFC5CDD5)
        val SilverLight = Color(0xFFB8C0C8)
        val Mint = Color(0xFF55D6A4)
        val MintLight = Color(0xFF9BE8C7)
        val Gold = Color(0xFFD9B66D)
        val Danger = Color(0xFFC43D3D)
        val Warning = Color(0xFFD59A00)
        val TajOrange = Color(0xFFFF7417)
        val TajCardSilver = Color(0xFF777F89)
        val TajPinkGlow = Color(0xFFFF168D)
        val TajButtonText = Color(0xFFFFFFFF)
        val DisabledSurface = Color(0xFFE5E9EC)
        val DisabledText = Color(0xFF777F89)
    }

    object Space {
        val X2 = 2.dp
        val X4 = 4.dp
        val X8 = 8.dp
        val X12 = 12.dp
        val X16 = 16.dp
        val X24 = 24.dp
        val X32 = 32.dp
        val X48 = 48.dp
        val X64 = 64.dp
    }

    object Shape {
        val Small = 8.dp
        val Medium = 12.dp
        val Large = 16.dp
        val ExtraLarge = 20.dp
        val Dialog = 24.dp
    }
}
