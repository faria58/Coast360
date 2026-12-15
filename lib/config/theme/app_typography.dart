import 'package:flutter/material.dart';

/// The app's type scale, for both scripts.
///
/// The modern feel comes from a *defined* scale and weight contrast, not a new
/// typeface: Latin rides the platform font (native, no bundle cost) and Bangla
/// rides the bundled Hind Siliguri. Sizes sit on one ratio (~1.25):
/// 11 · 13 · 14 · 16 · 18 · 20 · 22 · 24 · 28 · 34 · 40, so a heading is always
/// obviously a step above the text under it.
abstract final class AppTypography {
  /// Latin: the platform font. Roboto on Android reads well and costs nothing
  /// to ship; the scale, not the face, is what makes it look designed.
  static const TextTheme latin = TextTheme(
    displayLarge: TextStyle(
      fontSize: 40, height: 1.2, fontWeight: FontWeight.w700, letterSpacing: -0.5),
    displayMedium: TextStyle(
      fontSize: 34, height: 1.24, fontWeight: FontWeight.w700, letterSpacing: -0.5),
    displaySmall: TextStyle(
      fontSize: 28, height: 1.29, fontWeight: FontWeight.w700, letterSpacing: -0.4),
    headlineLarge: TextStyle(
      fontSize: 28, height: 1.3, fontWeight: FontWeight.w700, letterSpacing: -0.4),
    headlineMedium: TextStyle(
      fontSize: 24, height: 1.34, fontWeight: FontWeight.w700, letterSpacing: -0.3),
    headlineSmall: TextStyle(
      fontSize: 22, height: 1.36, fontWeight: FontWeight.w700, letterSpacing: -0.2),
    titleLarge: TextStyle(
      fontSize: 20, height: 1.3, fontWeight: FontWeight.w700, letterSpacing: -0.2),
    titleMedium: TextStyle(
      fontSize: 16, height: 1.38, fontWeight: FontWeight.w600, letterSpacing: -0.1),
    titleSmall: TextStyle(
      fontSize: 14, height: 1.42, fontWeight: FontWeight.w600),
    bodyLarge: TextStyle(fontSize: 16, height: 1.5),
    bodyMedium: TextStyle(fontSize: 14, height: 1.5),
    bodySmall: TextStyle(fontSize: 13, height: 1.45),
    labelLarge: TextStyle(fontSize: 15, height: 1.33, fontWeight: FontWeight.w600),
    labelMedium: TextStyle(fontSize: 13, height: 1.4, fontWeight: FontWeight.w500),
    labelSmall: TextStyle(fontSize: 11, height: 1.45, fontWeight: FontWeight.w500),
  );

  /// Bengali: Hind Siliguri, bundled.
  ///
  /// Two adjustments come from the script rather than from taste: everything
  /// runs looser than the Latin scale, because Bengali stacks a matra above and
  /// drops conjuncts below the baseline (clipping at Material's Latin-tuned
  /// heights), and the small sizes get a nudge because Bengali reads smaller
  /// and denser than Latin at the same point size.
  static const TextTheme bangla = TextTheme(
    displayLarge: TextStyle(fontFamily: banglaFontFamily, fontSize: 57, height: 1.35),
    displayMedium: TextStyle(fontFamily: banglaFontFamily, fontSize: 45, height: 1.35),
    displaySmall: TextStyle(fontFamily: banglaFontFamily, fontSize: 36, height: 1.35),
    headlineLarge: TextStyle(fontFamily: banglaFontFamily, fontSize: 32, height: 1.35),
    headlineMedium: TextStyle(fontFamily: banglaFontFamily, fontSize: 28, height: 1.35),
    headlineSmall: TextStyle(fontFamily: banglaFontFamily, fontSize: 24, height: 1.38),
    titleLarge: TextStyle(
      fontFamily: banglaFontFamily, fontSize: 22, height: 1.4, fontWeight: FontWeight.w600),
    titleMedium: TextStyle(
      fontFamily: banglaFontFamily, fontSize: 16, height: 1.45, fontWeight: FontWeight.w600),
    titleSmall: TextStyle(
      fontFamily: banglaFontFamily, fontSize: 14, height: 1.45, fontWeight: FontWeight.w600),
    bodyLarge: TextStyle(fontFamily: banglaFontFamily, fontSize: 17, height: 1.5),
    bodyMedium: TextStyle(fontFamily: banglaFontFamily, fontSize: 15, height: 1.5),
    bodySmall: TextStyle(fontFamily: banglaFontFamily, fontSize: 13, height: 1.5),
    labelLarge: TextStyle(
      fontFamily: banglaFontFamily, fontSize: 15, height: 1.4, fontWeight: FontWeight.w600),
    labelMedium: TextStyle(
      fontFamily: banglaFontFamily, fontSize: 13, height: 1.4, fontWeight: FontWeight.w500),
    labelSmall: TextStyle(
      fontFamily: banglaFontFamily, fontSize: 12, height: 1.4, fontWeight: FontWeight.w500),
  );
}

/// Hind Siliguri — bundled in `assets/fonts/`, never fetched at runtime.
///
/// The bundled bundles the `GSUB` tables that form conjuncts (যুক্তাক্ষর). An
/// offline-first app cannot download a font on first use, and leaving Bengali
/// to whatever the device ROM ships is a lottery on budget Android handsets.
const String banglaFontFamily = 'HindSiliguri';
