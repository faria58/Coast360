import 'package:flutter/material.dart';

import 'app_palette.dart';

/// COAST Foundation's palette, as public constants.
///
/// These are the **light** values, kept as `const` so widgets can use them in
/// `const` trees (the whole app was built against them). The light/dark
/// [ColorScheme]s in `app_color_scheme.dart` are the role-based source of
/// truth; these aliases exist so a widget that needs a fixed brand colour — a
/// shadow, a gradient, an icon on the brand surface — has a named place to read
/// it from instead of a literal.
///
/// [brandBlue] and [brandRed] are sampled from the supplied logo
/// (`assets/images/logo.png`) and are pinned by `test/config/theme/branding_test.dart`.
///
/// **Blue leads the interface, not red.** Red at this saturation is nearly
/// indistinguishable from the error colour below, and this app uses red to mean
/// something specific: an upload failed, a register was never synced, a figure
/// is overdue. Red stays on the logo, and on genuine errors.
///
/// **The dark theme reads roles from `ColorScheme`, not from here.** A value in
/// this file is a light-theme colour; a widget that must adapt to brightness
/// should read `Theme.of(context).colorScheme` or [AppSemantics].
abstract final class AppColors {
  // --- Brand --------------------------------------------------------------

  /// The waves. Sampled: `#006CB7`.
  static const Color brandBlue = AppPalette.blue500;

  /// The sun. Sampled: `#EF413A`. Reserved for the logo and accents.
  static const Color brandRed = AppPalette.red;

  /// The scheme's primary. Equal to [brandBlue] — pinned by test.
  static const Color primary = brandBlue;

  /// Depth for gradients and the status bar.
  static const Color primaryDark = AppPalette.blue600;

  /// A very light blue tint for active chips, highlighted cards and badges.
  static const Color primaryLight = AppPalette.blue50;

  /// The signature hero gradient: deep navy ink into brand blue. Used by the
  /// login header, the dashboard header and the drawer header.
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppPalette.ink800, AppPalette.blue600],
  );

  // --- Surfaces (light) ---------------------------------------------------

  static const Color scaffold = AppPalette.neutral50;
  static const Color surface = AppPalette.neutral0;
  static const Color surfaceContainer = AppPalette.neutral25;
  static const Color border = AppPalette.neutral200;
  static const Color borderSubtle = AppPalette.neutral100;
  static const Color fieldFill = AppPalette.neutral100;

  // --- Text (light) -------------------------------------------------------

  static const Color textPrimary = AppPalette.neutral900;
  static const Color textSecondary = AppPalette.neutral600;
  static const Color textHint = AppPalette.neutral400;

  // --- Semantic (light) ---------------------------------------------------
  // Named for meaning rather than hue, and each contrast-checked against
  // [surface] for outdoor readability. The dark counterparts live in
  // [AppSemantics].

  /// Collected / synced / money received.
  static const Color success = AppPalette.success;

  /// Queued, waiting to upload, partially paid.
  static const Color pending = AppPalette.pending;

  /// Failed upload, overdue, validation error. Deliberately a deeper, less
  /// saturated red than [brandRed] so the two never read as the same thing.
  static const Color danger = AppPalette.danger;

  /// Offline — neutral slate, not red. Being offline is the normal state for a
  /// field officer and must never read as an error.
  static const Color offline = AppPalette.offline;

  /// Amount still owed.
  static const Color due = AppPalette.due;
}
