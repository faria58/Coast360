import 'package:flutter/material.dart';

import 'app_palette.dart';

/// The semantic colours, as theme-aware roles.
///
/// They are not part of Material's [ColorScheme], so they ride in a
/// [ThemeExtension]: a widget reads [AppSemantics.of]`(context).success` and gets
/// the right value for the current brightness, where `AppColors.success` would
/// always hand back the light value.
///
/// Every value carries meaning, not just hue — a state is never signalled by
/// colour alone; the chip or row that uses one also carries an icon or a label.
@immutable
class AppSemantics extends ThemeExtension<AppSemantics> {
  const AppSemantics({
    required this.success,
    required this.pending,
    required this.danger,
    required this.offline,
    required this.due,
  });

  /// Collected / synced / money received.
  final Color success;

  /// Queued, waiting to upload, partially paid.
  final Color pending;

  /// Failed upload, overdue, validation error.
  final Color danger;

  /// Offline — neutral, never red.
  final Color offline;

  /// Amount still owed.
  final Color due;

  static const AppSemantics light = AppSemantics(
    success: AppPalette.success,
    pending: AppPalette.pending,
    danger: AppPalette.danger,
    offline: AppPalette.offline,
    due: AppPalette.due,
  );

  /// Lighter values, so the same roles survive on a dark surface.
  static const AppSemantics dark = AppSemantics(
    success: AppPalette.successDark,
    pending: AppPalette.pendingDark,
    danger: AppPalette.dangerDark,
    offline: AppPalette.offlineDark,
    due: AppPalette.dueDark,
  );

  static AppSemantics of(BuildContext context) =>
      Theme.of(context).extension<AppSemantics>() ?? light;

  @override
  AppSemantics copyWith({
    Color? success,
    Color? pending,
    Color? danger,
    Color? offline,
    Color? due,
  }) => AppSemantics(
    success: success ?? this.success,
    pending: pending ?? this.pending,
    danger: danger ?? this.danger,
    offline: offline ?? this.offline,
    due: due ?? this.due,
  );

  @override
  AppSemantics lerp(ThemeExtension<AppSemantics>? other, double t) {
    if (other is! AppSemantics) return this;
    return AppSemantics(
      success: Color.lerp(success, other.success, t)!,
      pending: Color.lerp(pending, other.pending, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      offline: Color.lerp(offline, other.offline, t)!,
      due: Color.lerp(due, other.due, t)!,
    );
  }
}
