import 'package:flutter/material.dart';

import 'app_palette.dart';

/// Light and dark [ColorScheme]s for the app.
///
/// Both are curated: seeded from the brand blue so unset roles stay on-hue, then
/// overridden so every role the product actually reads (surfaces, outlines,
/// text) is one of our own values rather than a generated one. Light and dark
/// are the *same roles with different values*, so a widget never branches on
/// brightness for colour.
abstract final class AppColorScheme {
  static ColorScheme light() {
    final base = ColorScheme.fromSeed(
      seedColor: AppPalette.blue500,
      brightness: Brightness.light,
    );
    return base.copyWith(
      primary: AppPalette.blue500,
      onPrimary: AppPalette.neutral0,
      primaryContainer: AppPalette.blue50,
      onPrimaryContainer: AppPalette.blue800,
      secondary: AppPalette.blue600,
      onSecondary: AppPalette.neutral0,
      secondaryContainer: AppPalette.blue50,
      onSecondaryContainer: AppPalette.blue800,
      tertiary: AppPalette.ink700,
      onTertiary: AppPalette.neutral0,
      error: AppPalette.danger,
      onError: AppPalette.neutral0,
      surface: AppPalette.neutral0,
      onSurface: AppPalette.neutral900,
      onSurfaceVariant: AppPalette.neutral600,
      surfaceContainerLowest: AppPalette.neutral0,
      surfaceContainerLow: AppPalette.neutral25,
      surfaceContainer: AppPalette.neutral50,
      surfaceContainerHigh: AppPalette.neutral100,
      surfaceContainerHighest: AppPalette.neutral200,
      outline: AppPalette.neutral300,
      outlineVariant: AppPalette.neutral200,
      inverseSurface: AppPalette.neutral900,
      onInverseSurface: AppPalette.neutral25,
      inversePrimary: AppPalette.blue300,
      shadow: AppPalette.ink900,
      scrim: AppPalette.ink900,
    );
  }

  static ColorScheme dark() {
    final base = ColorScheme.fromSeed(
      seedColor: AppPalette.blue500,
      brightness: Brightness.dark,
    );
    return base.copyWith(
      // Blue 500 is too dark to carry on a dark surface, so the dark primary
      // steps up to blue 300 for text and iconography.
      primary: AppPalette.blue300,
      onPrimary: AppPalette.blue900,
      primaryContainer: AppPalette.blue700,
      onPrimaryContainer: AppPalette.blue50,
      secondary: AppPalette.blue200,
      onSecondary: AppPalette.blue900,
      secondaryContainer: AppPalette.blue800,
      onSecondaryContainer: AppPalette.blue50,
      tertiary: AppPalette.neutral300,
      onTertiary: AppPalette.ink900,
      error: AppPalette.dangerDark,
      onError: AppPalette.ink900,
      // Convention: `surface` is the *elevated* colour (cards sit on it) and
      // `surfaceContainer` is the page behind them. In light, surface is the
      // whitest and the container is off-white; in dark it inverts to a lighter
      // card over a darker page. Keeping the convention means no widget has to
      // branch on brightness for a surface.
      surface: AppPalette.darkSurfaceContainer,
      onSurface: AppPalette.darkTextPrimary,
      onSurfaceVariant: AppPalette.darkTextSecondary,
      surfaceContainerLowest: AppPalette.ink900,
      surfaceContainerLow: AppPalette.darkSurface,
      surfaceContainer: AppPalette.darkSurface,
      surfaceContainerHigh: AppPalette.darkSurfaceHigh,
      surfaceContainerHighest: AppPalette.neutral800,
      outline: AppPalette.neutral500,
      outlineVariant: AppPalette.darkBorder,
      inverseSurface: AppPalette.darkTextPrimary,
      onInverseSurface: AppPalette.neutral900,
      inversePrimary: AppPalette.blue600,
      shadow: AppPalette.ink900,
      scrim: AppPalette.ink900,
    );
  }
}
