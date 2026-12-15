import 'package:flutter/material.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../authentication/domain/entities/module_access.dart';

/// Translates the login response's web display hints into Material equivalents.
///
/// Each module arrives with a FontAwesome class and a Bootstrap contextual
/// colour — `fa fa-university` / `bg-warning` for Micro Finance, and so on.
/// Those are the vendor's own choices, and officers who also use the web system
/// already associate each module with that symbol and colour. Honouring them
/// costs a lookup table and makes the two systems feel like one product.
///
/// Both lookups are keyword-based rather than exact-match, so a class the
/// vendor changes slightly (`fa fa-university ` arrives with a trailing space
/// today) still resolves, and anything unrecognised falls back rather than
/// rendering blank.
abstract final class ModuleVisuals {
  static IconData iconFor(OfficerModule module) {
    final source = '${module.iconClass ?? ''} ${module.name}'.toLowerCase();

    // Ordered most-specific first: "university" would otherwise be missed by a
    // broader match, and the module name is included as a fallback signal for
    // when the icon class is absent.
    const byKeyword = <String, IconData>{
      'university': Icons.account_balance_outlined,
      'micro finance': Icons.account_balance_outlined,
      'accusoft': Icons.receipt_long_outlined,
      'accounts': Icons.receipt_long_outlined,
      'users': Icons.groups_outlined,
      'human resource': Icons.groups_outlined,
      'globe': Icons.public_outlined,
      'global': Icons.public_outlined,
      'autoprefixer': Icons.admin_panel_settings_outlined,
      'administration': Icons.admin_panel_settings_outlined,
      'security': Icons.shield_outlined,
      'cog': Icons.settings_outlined,
      'chart': Icons.bar_chart_outlined,
      'file': Icons.description_outlined,
    };

    for (final entry in byKeyword.entries) {
      if (source.contains(entry.key)) return entry.value;
    }
    return Icons.widgets_outlined;
  }

  /// Maps the Bootstrap class to a colour of similar hue.
  ///
  /// Micro Finance arrives as `bg-warning` (amber). It is remapped to the app's
  /// primary teal because it is the one module with real functionality here —
  /// on this screen it must read as the live option, not as a caution.
  static Color colorFor(OfficerModule module) {
    if (module.isAvailableOnMobile) return AppColors.primary;

    return switch (module.colorClass?.toLowerCase().trim()) {
      'bg-primary' => const Color(0xFF3D5AFE),
      'bg-secondary' => const Color(0xFF6B7A78),
      'bg-success' => const Color(0xFF1B7F3B),
      'bg-warning' => const Color(0xFFB26A00),
      'bg-info' => const Color(0xFF0277BD),
      'bg-danger' => AppColors.danger,
      'bg-dark' => const Color(0xFF37474F),
      _ => AppColors.textSecondary,
    };
  }
}
