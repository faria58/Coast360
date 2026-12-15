import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/l10n/app_localizations.dart';
import '../../../../config/router/app_drawer.dart';
import '../../../../config/router/router.dart';
import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_shadows.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/collection_dao.dart';
import '../../../../core/database/daos/sync_dao.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/connectivity_service.dart';
import '../../../../core/services/working_date_service.dart';
import '../../../../core/utils/app_date.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../core/widgets/working_date_chip.dart';
import '../../../authentication/domain/entities/module_access.dart';
import '../../../authentication/domain/entities/officer.dart';
import '../../../authentication/presentation/cubit/auth_cubit.dart';

/// The home tab.
///
/// It answers one question at a time rather than listing everything:
///
/// * **Nothing on the device yet** — the only thing worth showing is a sync
///   call-to-action. An officer who has not downloaded anything cannot collect,
///   and a dashboard of zeroes would bury that.
/// * **Data on the device** — today's collection figures, an upload alert when
///   work is still queued, and the two entry points (Collection, Member entry).
///
/// There is deliberately no module list and no loan-proposal shortcut: neither
/// is part of the field officer's loop. Registers and per-register downloads
/// live on the Sync screen, so the dashboard stays a status view.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final officer = context.select<AuthCubit, Officer?>((c) => c.officer);
    final access = officer?.access ?? const ModuleAccess([]);
    final workingDate = getIt<WorkingDateService>();

    return Scaffold(
      backgroundColor: context.colors.surfaceContainer,
      drawer: const AppDrawer(),
      // No pull-to-refresh: every figure here is driven by a database stream
      // and updates the moment a collection is saved or a sync lands. A refresh
      // gesture would either do nothing, or quietly spend ~664 KB of an
      // officer's mobile data — syncing belongs on the Sync tab, deliberately.
      body: CustomScrollView(
        slivers: [
          _GreetingHeader(officer: officer, workingDate: workingDate),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverList.list(
              children: [
                const SizedBox(height: 16),
                _DashboardContent(access: access),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Picks between the sync call-to-action and the day's working view.
///
/// The switch is the number of members on the device: with none, there is
/// nothing to collect and the only useful action is to sync. That covers both
/// a never-synced managerial account (its register list still has to be
/// fetched) and a never-synced field account in one rule.
class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.access});

  final ModuleAccess access;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: getIt<SyncDao>().watchMemberCount(),
      builder: (context, snapshot) {
        // Before the first emission, show nothing rather than flashing the
        // sync card at an officer who already has data.
        if (!snapshot.hasData) return const SizedBox.shrink();
        if (snapshot.data == 0) return const _SyncCallToAction();
        return _SyncedContent(access: access);
      },
    );
  }
}

/// The one thing to do when the device is empty.
///
/// Its wording depends on whether the register list has already been fetched:
/// a managerial account that has synced but downloaded no register is told to
/// download one, not to sync again.
class _SyncCallToAction extends StatelessWidget {
  const _SyncCallToAction();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return StreamBuilder<List<RegisterRow>>(
      stream: getIt<SyncDao>().watchRegisters(),
      builder: (context, snapshot) {
        final hasRegisters = (snapshot.data ?? const <RegisterRow>[]).isNotEmpty;

        return _CtaCard(
          icon: hasRegisters
              ? Icons.cloud_download_outlined
              : Icons.sync_outlined,
          title: hasRegisters
              ? l10n.dashboardSyncCtaDownloadRegister
              : l10n.dashboardSyncCtaNone,
          action: l10n.actionSyncNow,
          onTap: () => context.pushNamed(AppRoutes.sync.name),
        );
      },
    );
  }
}

/// The day's working view: what has been collected, what is queued, and where
/// to record more.
class _SyncedContent extends StatelessWidget {
  const _SyncedContent({required this.access});

  final ModuleAccess access;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _TodayCard(),
        const _UploadAlert(),
        const SizedBox(height: 24),
        _SectionTitle(l10n.dashboardQuickActions),
        const SizedBox(height: 12),
        _QuickActions(access: access),
      ],
    );
  }
}

/// Prompts an upload the moment work is queued.
///
/// The queue is cash in the officer's hand that the server has not accepted
/// yet, so it is surfaced here rather than left for them to notice on the Sync
/// screen. Hidden entirely when the queue is empty.
class _UploadAlert extends StatelessWidget {
  const _UploadAlert();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pending = context.semantics.pending;

    return StreamBuilder<int>(
      stream: getIt<CollectionDao>().watchPendingCount(),
      builder: (context, snapshot) {
        final count = snapshot.data ?? 0;
        if (count == 0) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.only(top: 16),
          child: InkWell(
            onTap: () => context.pushNamed(AppRoutes.sync.name),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: pending.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: pending.withValues(alpha: 0.35)),
              ),
              child: Row(
                children: [
                  Icon(Icons.cloud_upload_outlined, color: pending),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      l10n.dashboardUploadAlertTitle(count),
                      style: context.texts.bodySmall?.copyWith(
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                        color: context.colors.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.dashboardUploadNow,
                    style: context.texts.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: pending,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A single, large call-to-action card on the brand colourless surface.
class _CtaCard extends StatelessWidget {
  const _CtaCard({
    required this.icon,
    required this.title,
    required this.action,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    floating: true,
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 48,
          width: 48,
          decoration: BoxDecoration(
            color: context.colors.primaryContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, size: 24, color: context.colors.primary),
        ),
        const SizedBox(height: 16),
        Text(
          title,
          style: context.texts.bodyLarge?.copyWith(
            height: 1.35,
            fontWeight: FontWeight.w600,
            color: context.colors.onSurface,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Text(
              action,
              style: context.texts.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: context.colors.primary,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.arrow_forward, size: 16, color: context.colors.primary),
          ],
        ),
      ],
    ),
  );
}

/// Height of the dashboard's expanded header.
///
/// Three things eat into a fixed header height, and getting any of them wrong
/// clips the working date — the one item on this screen that must stay legible:
///
/// * **The status bar.** The header's content sits inside a `SafeArea`, so the
///   inset is subtracted from this height rather than added around it. Leaving
///   it out is what caused a 2px overflow on device while a test that omitted
///   the inset passed happily.
/// * **The app bar row**, cleared by 48px of top padding so the greeting does
///   not run under the menu button.
/// * **Font scale.** Android users routinely run 1.15–1.3x and field staff more
///   than most, so the text block grows with it — deliberately uncapped. An
///   earlier version clamped the height at 1.5x while the text kept scaling to
///   2.0x, which guaranteed an overflow at exactly the accessibility settings
///   that need the space most. The header is an unpinned sliver that scrolls
///   away, so a tall one at a large font size costs nothing permanent.
///
/// Exposed so the widget and its test compute the same number — the earlier
/// version had the test reproducing the arithmetic by hand, which let the two
/// drift apart.
double dashboardHeaderHeight(BuildContext context) {
  const contentHeight = 104.0;
  const chromePadding = 64.0; // 48 top to clear the app bar, 16 bottom.

  final textScale = MediaQuery.textScalerOf(context).scale(1);
  final statusBar = MediaQuery.paddingOf(context).top;

  return statusBar + chromePadding + contentHeight * textScale;
}

/// Gradient header carrying identity, the working date and connection state.
///
/// The working date sits here rather than in a menu because stamping a day of
/// cash against the wrong date is silent and expensive to unpick.
class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({required this.officer, required this.workingDate});

  final Officer? officer;
  final WorkingDateService workingDate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = officer?.name.trim() ?? '';
    final firstName = name.isEmpty ? '' : name.split(RegExp(r'\s+')).first;

    final expandedHeight = dashboardHeaderHeight(context);

    return SliverAppBar(
      pinned: false,
      floating: false,
      expandedHeight: expandedHeight,
      backgroundColor: AppColors.brandGradient.colors.first,
      foregroundColor: Colors.white,
      leading: IconButton(
        icon: const Icon(Icons.menu),
        tooltip: l10n.menu,
        onPressed: () => Scaffold.of(context).openDrawer(),
      ),
      actions: const [_ConnectionPill(), SizedBox(width: 12)],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(gradient: AppColors.brandGradient),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 48, 20, 16),
              // Bottom-aligned and sized to its content, so the column can
              // never be asked to fit into less than it needs. A long office
              // name ellipsises rather than forcing a second line.
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      firstName.isEmpty
                          ? l10n.dashboardWelcome
                          : l10n.dashboardGreeting(firstName),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      officer?.officeName ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _WorkingDateBanner(service: workingDate),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WorkingDateBanner extends StatelessWidget {
  const _WorkingDateBanner({required this.service});

  final WorkingDateService service;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final backdated = service.isBackdated;

        return InkWell(
          onTap: () => pickWorkingDate(context, service),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              // Amber when the date is not today. A backdated entry is
              // legitimate but must never happen unnoticed.
              color: backdated
                  ? context.semantics.pending.withValues(alpha: 0.9)
                  : Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.event_outlined, size: 16, color: Colors.white),
                const SizedBox(width: 8),
                // Flexible because the label is translated — the Bangla for
                // "Working date" is longer than the English, and this sits
                // inside a fixed-height header.
                Flexible(
                  child: Text(
                    '${l10n.workingDate}: ${AppDate.display(service.current)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.edit_outlined, size: 13, color: Colors.white),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ConnectionPill extends StatelessWidget {
  const _ConnectionPill();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final connectivity = getIt<ConnectivityService>();

    return StreamBuilder<bool>(
      initialData: connectivity.isOnline,
      stream: connectivity.onStatusChanged,
      builder: (context, snapshot) {
        final online = snapshot.data ?? false;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                online ? Icons.wifi : Icons.wifi_off,
                size: 14,
                color: Colors.white,
              ),
              const SizedBox(width: 6),
              Text(
                online ? l10n.syncStatusSynced : l10n.syncStatusOffline,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Today's collection figures, and what is still waiting to upload.
class _TodayCard extends StatelessWidget {
  const _TodayCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dao = getIt<CollectionDao>();
    final workingDate = getIt<WorkingDateService>();

    return ListenableBuilder(
      listenable: workingDate,
      builder: (context, _) {
        return StreamBuilder<List<CollectionRow>>(
          stream: dao.watchCollectionsOn(workingDate.current),
          builder: (context, snapshot) {
            final rows = snapshot.data ?? const <CollectionRow>[];
            final total = rows.fold<double>(0, (sum, r) => sum + r.totalAmount);

            return Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: context.colors.outlineVariant),
                boxShadow: AppShadows.card,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.dashboardCollectedToday,
                        style: context.texts.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: context.semantics.success.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          l10n.dashboardMembersCollected(rows.length),
                          style: context.texts.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: context.semantics.success,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  MoneyText(
                    total,
                    tone: MoneyTone.received,
                    style: const TextStyle(fontSize: 30),
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1),
                  const SizedBox(height: 14),
                  const _PendingRow(),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _PendingRow extends StatelessWidget {
  const _PendingRow();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dao = getIt<CollectionDao>();
    final semantics = context.semantics;

    return StreamBuilder<int>(
      stream: dao.watchPendingCount(),
      builder: (context, snapshot) {
        final pending = snapshot.data ?? 0;
        final clear = pending == 0;
        final color = clear ? semantics.success : semantics.pending;

        return InkWell(
          onTap: () => context.pushNamed(AppRoutes.sync.name),
          child: Row(
            children: [
              Icon(
                clear ? Icons.cloud_done_outlined : Icons.cloud_upload_outlined,
                size: 18,
                color: color,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  clear
                      ? l10n.dashboardEverythingUploaded
                      : l10n.dashboardWaitingToUpload(pending),
                  style: context.texts.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 18,
                color: context.colors.onSurfaceVariant,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.access});

  final ModuleAccess access;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Row(
      children: [
        Expanded(
          child: _ActionTile(
            icon: Icons.payments_outlined,
            label: l10n.dashboardCollection,
            onTap: () => context.pushNamed(AppRoutes.collectionRegisters.name),
          ),
        ),
        if (access.can(MobileFeature.memberEntry)) ...[
          const SizedBox(width: 12),
          Expanded(
            child: _ActionTile(
              icon: Icons.person_add_alt_1_outlined,
              label: l10n.dashboardMemberEntry,
              onTap: () => context.pushNamed(AppRoutes.memberEntry.name),
            ),
          ),
        ],
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    floating: true,
    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
    child: Column(
      children: [
        Container(
          height: 44,
          width: 44,
          decoration: BoxDecoration(
            color: context.colors.primaryContainer,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, size: 22, color: context.colors.primary),
        ),
        const SizedBox(height: 12),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          style: context.texts.labelSmall?.copyWith(
            height: 1.25,
            fontWeight: FontWeight.w600,
            color: context.colors.onSurface,
          ),
        ),
      ],
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: context.texts.titleSmall?.copyWith(
      fontWeight: FontWeight.w700,
      color: context.colors.onSurface,
    ),
  );
}
