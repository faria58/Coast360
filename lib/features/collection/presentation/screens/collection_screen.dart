import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/l10n/app_localizations.dart';
import '../../../../config/router/router.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/sync_dao.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/utils/app_date.dart';
import 'collection_groups_screen.dart';

/// The Collection entry.
///
/// Two kinds of account reach it and they do not see the same thing:
///
/// * **A field/CDO account** has members but no registers — they arrive with the
///   discovery call — so there is nothing to pick. The group list *is* the root,
///   and Back leads straight to the dashboard.
/// * **A managerial account** has registers, so the register picker is the root
///   and a register's groups open on top of it.
///
/// Either way this route is pushed from the dashboard, so its back button goes
/// home.
class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: getIt<SyncDao>().watchMemberCount(),
      builder: (context, memberSnapshot) {
        return StreamBuilder<List<RegisterRow>>(
          stream: getIt<SyncDao>().watchRegisters(),
          builder: (context, registerSnapshot) {
            final registers = registerSnapshot.data;
            final members = memberSnapshot.data;
            if (registers == null || members == null) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (registers.isEmpty && members > 0) {
              // Field/CDO account: groups under the discovery register id (0)
              // are the root.
              return const CollectionGroupsScreen(registerId: 0);
            }
            return _RegisterPicker(registers: registers);
          },
        );
      },
    );
  }
}

/// Register picker for a managerial account.
///
/// A register that was never downloaded has no members behind it, so it is
/// disabled rather than opening an empty sheet.
class _RegisterPicker extends StatelessWidget {
  const _RegisterPicker({required this.registers});

  final List<RegisterRow> registers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.collectionRegisters),
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined),
            tooltip: l10n.dashboardTitle,
            onPressed: () => context.goNamed(AppRoutes.dashboard.name),
          ),
        ],
      ),
      body: registers.isEmpty
          ? _NothingSynced(
        onSync: () =>
            context.pushReplacementNamed(AppRoutes.sync.name),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: registers.length,
        itemBuilder: (context, index) {
          final register = registers[index];
          final synced = register.lastSyncedAt != null;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: ListTile(
                enabled: synced,
                onTap: synced
                    ? () => context.pushNamed(
                  AppRoutes.collectionGroups.name,
                  pathParameters: {'registerId': '${register.id}'},
                )
                    : null,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                title: Text(
                  register.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  synced
                      ? l10n.syncLastSynced(
                    AppDate.displayDateTime(register.lastSyncedAt!),
                  )
                      : l10n.syncNeverSynced,
                ),
                trailing: Icon(
                  synced ? Icons.chevron_right : Icons.cloud_off_outlined,
                  color: synced ? null : context.colors.onSurfaceVariant,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _NothingSynced extends StatelessWidget {
  const _NothingSynced({required this.onSync});

  final VoidCallback onSync;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_download_outlined,
              size: 56,
              color: context.colors.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.syncNeverSynced,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.collectionSyncFirst,
              textAlign: TextAlign.center,
              style: TextStyle(color: context.colors.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onSync,
              icon: const Icon(Icons.download_outlined),
              label: Text(l10n.actionSyncNow),
            ),
          ],
        ),
      ),
    );
  }
}