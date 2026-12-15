import 'package:flutter/animation.dart';

/// Motion tokens.
///
/// Short and eased-out. Entrances decelerate sharply; exits run faster than
/// entrances. Nothing here uses a spring or a bounce — those read as a toy, and
/// this is a tool. Widgets that animate should read these rather than picking
/// their own durations, and must respect `MediaQuery.disableAnimations`.
abstract final class AppMotion {
  /// State changes: ripple fades, chip toggles.
  static const Duration fast = Duration(milliseconds: 150);

  /// The default: a section appearing, a row expanding.
  static const Duration base = Duration(milliseconds: 220);

  /// Larger transitions: route changes, a sheet sliding up.
  static const Duration slow = Duration(milliseconds: 320);

  static const Curve standard = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Curve emphasized = Cubic(0.05, 0.7, 0.1, 1.0);
}
