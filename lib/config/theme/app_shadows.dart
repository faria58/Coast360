import 'package:flutter/widgets.dart';

/// Elevation shadows.
///
/// Every shadow is **tinted navy**, not grey — a grey shadow on a cool surface
/// reads as dirt. The tint is the brand ink at low alpha, so elevation feels like
/// part of the same family as the chrome. On dark surfaces, shadows barely read;
/// there the surface-container steps carry the depth instead.
abstract final class AppShadows {
  /// Resting cards and tiles.
  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x0F071624), blurRadius: 14, offset: Offset(0, 4)),
  ];

  /// Raised surfaces: the sync CTA, the login form card.
  static const List<BoxShadow> raised = [
    BoxShadow(color: Color(0x1A071624), blurRadius: 24, offset: Offset(0, 8)),
  ];

  /// Overlays: dialogs, menus, floating sheets.
  static const List<BoxShadow> overlay = [
    BoxShadow(color: Color(0x24071624), blurRadius: 40, offset: Offset(0, 16)),
  ];
}
