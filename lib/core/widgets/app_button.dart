import 'package:flutter/material.dart';

import '../../config/theme/app_radius.dart';
import '../../config/theme/app_shadows.dart';
import '../../config/theme/theme_context.dart';

/// The shared action button.
///
/// One height and one radius across the whole app, so a "Save" on the login
/// screen and a "Sync" on the dashboard are the same physical target. The
/// variants cover the three weights of action: [primary] for the one thing the
/// screen is for, [outlined] and [tonal] for the rest, [text] for the quietest.
///
/// Reads its colours from the theme, so it works in light and dark without a
/// branch. 52dp is comfortably above the 48dp minimum, for gloved or wet hands.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.busy = false,
  });

  const AppButton.primary({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.busy = false,
  }) : variant = AppButtonVariant.primary;

  const AppButton.outlined({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.busy = false,
  }) : variant = AppButtonVariant.outlined;

  const AppButton.tonal({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.busy = false,
  }) : variant = AppButtonVariant.tonal;

  const AppButton.text({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.busy = false,
  }) : variant = AppButtonVariant.text;

  final String label;
  final Widget? icon;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool busy;

  /// Standard height across all buttons in the app (52dp touch target).
  static const double height = 52.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    const shape = RoundedRectangleBorder(borderRadius: AppRadius.mdAll);

    final foreground = switch (variant) {
      AppButtonVariant.primary => colors.onPrimary,
      AppButtonVariant.tonal => colors.onPrimaryContainer,
      _ => colors.onSurface,
    };

    final content = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (busy) ...[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
          ),
          const SizedBox(width: 8),
        ] else if (icon != null) ...[
          icon!,
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            label,
            style: context.texts.labelLarge?.copyWith(color: foreground),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    final onTap = busy ? null : onPressed;
    const padding = EdgeInsets.symmetric(horizontal: 16);

    switch (variant) {
      case AppButtonVariant.primary:
        return DecoratedBox(
          // A faint brand shadow lifts the primary action off the page.
          decoration: BoxDecoration(
            borderRadius: AppRadius.mdAll,
            boxShadow: onTap == null ? null : AppShadows.card,
          ),
          child: FilledButton(
            onPressed: onTap,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(height),
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              elevation: 0,
              shape: shape,
              padding: padding,
            ),
            child: content,
          ),
        );
      case AppButtonVariant.tonal:
        return FilledButton(
          onPressed: onTap,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(height),
            backgroundColor: colors.primaryContainer,
            foregroundColor: colors.onPrimaryContainer,
            elevation: 0,
            shape: shape,
            padding: padding,
          ),
          child: content,
        );
      case AppButtonVariant.outlined:
        return OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(height),
            foregroundColor: colors.onSurface,
            backgroundColor: colors.surface,
            side: BorderSide(color: colors.outline),
            shape: shape,
            padding: padding,
          ),
          child: content,
        );
      case AppButtonVariant.text:
        return TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            minimumSize: const Size.fromHeight(height),
            foregroundColor: colors.primary,
            shape: shape,
            padding: padding,
          ),
          child: content,
        );
    }
  }
}

enum AppButtonVariant { primary, outlined, tonal, text }
