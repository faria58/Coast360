import 'package:flutter/material.dart';

import '../../config/l10n/app_localizations.dart';
import '../../config/theme/theme_context.dart';
import '../services/connectivity_service.dart';

/// Always-visible sync state.
///
/// Three states, and the colour choices matter:
///
/// * **Synced** (green) — nothing queued, connection available.
/// * **N pending** (amber) — work is saved locally and waiting. Amber, not red:
///   the work is safe, it just hasn't left the device.
/// * **Offline** (grey) — deliberately neutral. For a field officer offline is
///   the normal condition, and colouring it red would train them to ignore a
///   warning colour that elsewhere means something is actually wrong.
///
/// Tapping opens the sync centre, which is the only place a "why hasn't this
/// uploaded" question can be answered.
class SyncStatusChip extends StatelessWidget {
  const SyncStatusChip({
    super.key,
    required this.connectivity,
    required this.pendingCount,
    this.onTap,
  });

  final ConnectivityService connectivity;

  /// Number of outbox entries not yet accepted by the server.
  final int pendingCount;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final semantics = context.semantics;

    return StreamBuilder<bool>(
      initialData: connectivity.isOnline,
      stream: connectivity.onStatusChanged,
      builder: (context, snapshot) {
        final online = snapshot.data ?? false;

        final (Color color, IconData icon, String label) = switch ((
          online,
          pendingCount,
        )) {
          (_, final count) when count > 0 => (
            semantics.pending,
            Icons.cloud_upload_outlined,
            l10n.syncStatusPending(count),
          ),
          (false, _) => (
            semantics.offline,
            Icons.cloud_off_outlined,
            l10n.syncStatusOffline,
          ),
          _ => (
            semantics.success,
            Icons.cloud_done_outlined,
            l10n.syncStatusSynced,
          ),
        };

        return InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
