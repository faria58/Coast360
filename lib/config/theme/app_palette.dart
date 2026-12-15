import 'package:flutter/material.dart';

/// Raw colour ramps for the COAST MFI theme.
///
/// This is the only file with literal colour values. [AppColors] and the
/// light/dark [ColorScheme]s both read from here, so the whole product can be
/// re-toned from one place.
///
/// Steps were derived in OKLCH (equal lightness steps read as equal steps to
/// the eye) and emitted as sRGB, which is all Flutter takes. Chroma is clamped
/// at the ends of each ramp — a near-white with high chroma burns, a near-black
/// with high chroma goes muddy. The neutrals carry a whisper of the brand hue
/// (chroma well under 0.02) so surfaces feel authored rather than empty grey.
abstract final class AppPalette {
  // --- Brand blue ---------------------------------------------------------
  // 500 is the sampled logo blue; 600 is the header/gradient depth.

  static const blue50 = Color(0xFFEBF4FA);
  static const blue100 = Color(0xFFCDE5F7);
  static const blue200 = Color(0xFF9BCBF0);
  static const blue300 = Color(0xFF63AEE6);
  static const blue400 = Color(0xFF2E8FD9);
  static const blue500 = Color(0xFF006CB7);
  static const blue600 = Color(0xFF00508A);
  static const blue700 = Color(0xFF00406F);
  static const blue800 = Color(0xFF003054);
  static const blue900 = Color(0xFF062338);

  // --- Ink / navy ---------------------------------------------------------
  // The darker, less "blue" tone that gives the chrome its two-tone depth.

  static const ink700 = Color(0xFF0D2038);
  static const ink800 = Color(0xFF0A1A2F);
  static const ink900 = Color(0xFF071624);

  // --- Neutrals (tinted toward the brand hue) -----------------------------

  static const neutral0 = Color(0xFFFFFFFF);
  static const neutral25 = Color(0xFFF8FAFC);
  static const neutral50 = Color(0xFFF6F8FA);
  static const neutral100 = Color(0xFFEEF2F6);
  static const neutral200 = Color(0xFFE2E7ED);
  static const neutral300 = Color(0xFFCBD4DE);
  static const neutral400 = Color(0xFF8F9DAA);
  static const neutral500 = Color(0xFF6E7E8F);
  static const neutral600 = Color(0xFF5A6773);
  static const neutral700 = Color(0xFF3D4854);
  static const neutral800 = Color(0xFF26313D);
  static const neutral900 = Color(0xFF16212B);
  static const neutral950 = Color(0xFF0B141C);

  // --- Brand red ----------------------------------------------------------

  /// The sun. Reserved for the logo, never chrome or error.
  static const red = Color(0xFFEF413A);

  // --- Semantic: light ----------------------------------------------------

  static const success = Color(0xFF1B7F3B);
  static const pending = Color(0xFFB26A00);
  static const danger = Color(0xFFC62828);
  static const offline = Color(0xFF6B7A88);
  static const due = Color(0xFF8A4B00);

  // --- Semantic: dark (lighter, so they survive on a dark surface) --------

  static const successDark = Color(0xFF4CC38A);
  static const pendingDark = Color(0xFFE0A33A);
  static const dangerDark = Color(0xFFF26B60);
  static const offlineDark = Color(0xFF8B99A8);
  static const dueDark = Color(0xFFE7B567);

  // --- Dark surfaces ------------------------------------------------------

  static const darkSurface = Color(0xFF0E1621);
  static const darkSurfaceContainer = Color(0xFF141E2B);
  static const darkSurfaceHigh = Color(0xFF1B2735);
  static const darkBorder = Color(0xFF26313D);
  static const darkTextPrimary = Color(0xFFE7EEF5);
  static const darkTextSecondary = Color(0xFFA9B8C6);
  static const darkTextHint = Color(0xFF6E7E8F);
}
