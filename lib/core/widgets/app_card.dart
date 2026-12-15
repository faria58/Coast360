import 'package:flutter/material.dart';

import '../../config/theme/app_radius.dart';
import '../../config/theme/app_shadows.dart';
import '../../config/theme/theme_context.dart';

/// The one card surface used across the app.
///
/// Replaces the hand-rolled `Container(decoration: BoxDecoration(...))` cards
/// that had drifted into several radii, borders and tints. Flat by default
/// (surface + hairline); [floating] adds the soft navy-tinted shadow for a card
/// that should sit above the page — the sync prompt, the login form.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.floating = false,
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool floating;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final decoration = BoxDecoration(
      color: color ?? colors.surface,
      borderRadius: AppRadius.lgAll,
      border: Border.all(color: borderColor ?? colors.outlineVariant),
      boxShadow: floating ? AppShadows.card : null,
    );

    final content = Container(
      padding: padding,
      decoration: decoration,
      child: child,
    );

    if (onTap == null) return content;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.lgAll,
        child: content,
      ),
    );
  }
}
