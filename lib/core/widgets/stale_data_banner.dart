import 'package:flutter/material.dart';

import '../../config/l10n/app_localizations.dart';

import '../../config/theme/theme_context.dart';
import '../utils/data_freshness.dart';

/// Warns that the figures on screen may no longer match the server.
///
/// Shown on the daily sheet — the one screen where an old due turns directly
/// into the wrong amount of cash being taken. It states the age rather than a
/// timestamp, because "synced 9 hours ago" prompts a decision and
/// "08 Sep 2026, 6:12 AM" does not.
///
/// It warns rather than blocks. An officer standing in front of a member with
/// no signal still has to collect, and a stale figure they know about is far
/// better than a locked screen.
class StaleDataBanner extends StatelessWidget {
  const StaleDataBanner({
    super.key,
    required this.lastSyncedAt,
    this.onRefresh,
  });

  final DateTime? lastSyncedAt;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final freshness = DataFreshness.of(lastSyncedAt);
    if (!freshness.needsAttention) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final semantics = context.semantics;
    final age = lastSyncedAt == null
        ? ''
        : DataFreshness.describeAge(lastSyncedAt!, l10n: l10n);

    final (Color color, String message) = switch (freshness) {
      DataFreshness.none => (semantics.danger, l10n.staleNeverDownloaded),
      DataFreshness.stale => (semantics.danger, l10n.staleOld(age)),
      _ => (semantics.pending, l10n.staleAgeing(age)),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      color: color.withValues(alpha: 0.09),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.history, size: 17, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: context.texts.bodySmall?.copyWith(
                height: 1.35,
                color: context.colors.onSurface,
              ),
            ),
          ),
          if (onRefresh != null) ...[
            const SizedBox(width: 8),
            TextButton(
              onPressed: onRefresh,
              style: TextButton.styleFrom(
                foregroundColor: color,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(l10n.refresh),
            ),
          ],
        ],
      ),
    );
  }
}
