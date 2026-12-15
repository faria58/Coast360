import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/l10n/app_localizations.dart';
import '../../../../config/router/router.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/sync_dao.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/working_date_service.dart';
import '../../../../core/widgets/working_date_chip.dart';

import '../widgets/group_card.dart';

/// Groups in a register, each showing how far through it the officer is.
///
/// The progress figure is the point of this screen: an officer working a route
/// needs to see at a glance which group to visit next, without opening each one.
class CollectionGroupsScreen extends StatelessWidget {
  const CollectionGroupsScreen({super.key, required this.registerId});

  final int registerId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final syncDao = getIt<SyncDao>();
    final workingDate = getIt<WorkingDateService>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.collectionGroups),
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined),
            tooltip: l10n.dashboardTitle,
            onPressed: () => context.goNamed(AppRoutes.dashboard.name),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(40),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 4),
              child: WorkingDateChip(
                service: workingDate,
                onTap: () => pickWorkingDate(context, workingDate),
              ),
            ),
          ),
        ),
      ),
      body: StreamBuilder<List<GroupRow>>(
        stream: syncDao.watchGroups(registerId),
        builder: (context, snapshot) {
          final groups = snapshot.data;
          if (groups == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (groups.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  l10n.collectionNoGroups,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.colors.onSurfaceVariant),
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: groups.length,
            itemBuilder: (context, index) =>
                GroupCard(group: groups[index], registerId: registerId),
          );
        },
      ),
    );
  }
}