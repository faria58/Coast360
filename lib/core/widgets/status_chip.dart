import 'package:flutter/material.dart';

import '../../config/theme/app_radius.dart';
import '../../config/theme/theme_context.dart';

/// A status pill: colour **and** an icon **and** a label.
///
/// State is never carried by colour alone, so every tone ships with a shape the
/// eye can read in glare or through a colour-vision filter.
enum StatusTone { success, pending, danger, offline, info }

class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    required this.tone,
    this.icon,
  });

  final String label;
  final StatusTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final semantics = context.semantics;
    final color = switch (tone) {
      StatusTone.success => semantics.success,
      StatusTone.pending => semantics.pending,
      StatusTone.danger => semantics.danger,
      StatusTone.offline => semantics.offline,
      StatusTone.info => context.colors.primary,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: AppRadius.pillAll,
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.1,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
