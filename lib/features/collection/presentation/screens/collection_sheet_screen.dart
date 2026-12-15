import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/l10n/app_localizations.dart';
import '../../../../config/router/router.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/sync_dao.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/working_date_service.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../core/widgets/stale_data_banner.dart';
import '../../../../core/widgets/working_date_chip.dart';
import '../../../authentication/presentation/cubit/auth_cubit.dart';
import '../cubit/collection_sheet_cubit.dart';
import '../widgets/member_collection_row.dart';

/// The group's daily sheet — every member on one page, in register order.
///
/// An officer stands in front of a group of 26 (up to 59 in the live data) and
/// works down the list in the same order as the paper book they are
/// reconciling against. Each row is read-only; tapping a member opens their
/// collection form, and saving it writes that member to the device at once.
/// A crash cannot lose what has already been handed over.
class CollectionSheetScreen extends StatelessWidget {
  const CollectionSheetScreen({
    super.key,
    required this.groupId,
    required this.registerId,
  });

  final int groupId;
  final int registerId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CollectionSheetCubit>()..load(groupId),
      child: _SheetView(registerId: registerId),
    );
  }
}

class _SheetView extends StatelessWidget {
  const _SheetView({required this.registerId});

  final int registerId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final workingDate = getIt<WorkingDateService>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.collectionTitle),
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
              child: WorkingDateChip(service: workingDate),
            ),
          ),
        ),
      ),
      body: BlocBuilder<CollectionSheetCubit, CollectionSheetState>(
        builder: (context, state) {
          if (state.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          final visible = state.visible;
          final officer = context.read<AuthCubit>().officer;

          return Column(
            children: [
              // How old these figures are matters most here: a stale due turns
              // straight into the wrong amount of cash being taken.
              _Staleness(registerId: registerId),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                child: TextField(
                  onChanged: context.read<CollectionSheetCubit>().search,
                  decoration: InputDecoration(
                    hintText: l10n.searchMembersHint,
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
              ),
              Expanded(
                child: visible.isEmpty
                    ? Center(
                  child: Text(
                    l10n.searchNoResults,
                    style: TextStyle(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                )
                    : ListView.builder(
                  // Clears the search keyboard, which otherwise covers
                  // half the list.
                  keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.only(bottom: 8),
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final entry = visible[index];
                    return MemberCollectionRow(
                      // Keyed by member so recycling rebinds the right
                      // controllers to the right person.
                      key: ValueKey(entry.member.id),
                      entry: entry,
                      onCommit: (row) async {
                        final messenger = ScaffoldMessenger.of(context);
                        final saved = await context
                            .read<CollectionSheetCubit>()
                            .saveEntry(
                          member: entry,
                          row: row,
                          registerId: registerId,
                          officeId: officer?.officeId ?? 0,
                          workingDate: workingDate.current,
                        );
                        // Refused, with nothing written, while this
                        // member's earlier entry is mid-upload.
                        if (!saved) {
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(l10n.collectionBeingSent),
                            ),
                          );
                        }
                      },
                    );
                  },
                ),
              ),
              _SummaryBar(state: state),
            ],
          );
        },
      ),
    );
  }
}

/// Running totals for the group, pinned where the officer can always see them.
///
/// The design's headline figures: **Cash in** is everything taken this visit,
/// **Cash out** is what was handed straight back in refunds. The difference is
/// the money that stays in the bag, and that is the figure the officer
/// reconciles against before leaving — so it stays visible rather than living
/// at the end of a long list.
class _SummaryBar extends StatelessWidget {
  const _SummaryBar({required this.state});

  final CollectionSheetState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border(top: BorderSide(color: context.colors.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.sheetSummary(
                        state.collectedCount,
                        state.members.length,
                      ),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: context.colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Wrap(
                      spacing: 10,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${l10n.collectionCashIn} ',
                          style: TextStyle(
                            fontSize: 11,
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                        MoneyText(
                          state.collectedAmount,
                          tone: MoneyTone.received,
                          style: const TextStyle(fontSize: 11.5),
                        ),
                        if (state.refundedAmount > 0) ...[
                          Text(
                            '${l10n.collectionCashOut} ',
                            style: TextStyle(
                              fontSize: 11,
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                          MoneyText(
                            state.refundedAmount,
                            tone: MoneyTone.plain,
                            style: const TextStyle(fontSize: 11.5),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              MoneyText(
                state.collectedAmount - state.refundedAmount,
                tone: MoneyTone.received,
                style: const TextStyle(fontSize: 17),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reads the register's last sync time for the staleness warning.
class _Staleness extends StatefulWidget {
  const _Staleness({required this.registerId});

  final int registerId;

  @override
  State<_Staleness> createState() => _StalenessState();
}

class _StalenessState extends State<_Staleness> {
  late final Stream<List<RegisterRow>> _registersStream;

  @override
  void initState() {
    super.initState();
    _registersStream = getIt<SyncDao>().watchRegisters();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<RegisterRow>>(
      stream: _registersStream,
      builder: (context, snapshot) {
        final matches =
            snapshot.data?.where((r) => r.id == widget.registerId).toList() ??
                const <RegisterRow>[];
        if (matches.isEmpty) return const SizedBox.shrink();

        return StaleDataBanner(lastSyncedAt: matches.first.lastSyncedAt);
      },
    );
  }
}