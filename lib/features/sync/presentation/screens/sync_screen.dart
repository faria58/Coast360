import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/l10n/app_localizations.dart';
import '../../../../config/router/router.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/utils/app_date.dart';
import '../../../collection/presentation/widgets/group_card.dart';
import '../../domain/entities/sync_progress.dart';
import '../cubit/sync_cubit.dart';
import '../widgets/outbox_section.dart';

/// The sync centre.
///
/// Two halves, per the plan: what has been downloaded, and what is waiting to
/// upload. The upload half is wired in with the collection module — until then
/// it states plainly that there is nothing queued rather than pretending the
/// section does not exist.
class SyncScreen extends StatelessWidget {
  const SyncScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<SyncCubit>(),
      child: const _SyncView(),
    );
  }
}

class _SyncView extends StatelessWidget {
  const _SyncView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.syncTitle)),
      body: BlocBuilder<SyncCubit, SyncViewState>(
        builder: (context, state) {
          final progress = state.progress;

          // A field/CDO account has no registers to download one at a time —
          // its members arrived with the discovery call — so the register list
          // is replaced by the CDO's groups with member progress.
          final fieldAccount =
              state.memberCount > 0 && state.registers.isEmpty;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _SectionHeading(l10n.syncPullHeading),
              const SizedBox(height: 8),
              if (fieldAccount) ...[
                if (state.groups.isNotEmpty)
                  for (final group in state.groups)
                    GroupCard(group: group, registerId: 0)
                else
                  _MembersSyncedNotice(count: state.memberCount),
              ] else
                _RegisterList(
                  registers: state.registers,
                  progress: progress,
                  online: state.online,
                  busy: state.running,
                  onRefresh: (register) => _syncRegister(context, register),
                ),
              if (progress != null && progress.finished) ...[
                const SizedBox(height: 10),
                if (progress.noRegistersAssigned)
                  const _NoRegistersNotice()
                else if (fieldAccount && state.groups.isNotEmpty)
                  _MembersSyncedNotice(count: state.memberCount)
                else if (!fieldAccount)
                  _RunSummary(progress: progress),
              ],
              const SizedBox(height: 16),
              FilledButton.icon(
                // Discovery only: fetches the register list (managerial) or the
                // members and groups (field). Downloading a register is a
                // separate, deliberate per-register action — there is no
                // "download everything" button on purpose.
                //
                // Disabled offline rather than allowed to fail: a tap that
                // does nothing visible reads as a broken app, and the officer
                // retries instead of moving on.
                onPressed: state.running || !state.online
                    ? null
                    : () => _syncNow(context),
                icon: state.running
                    ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(Icons.download_outlined),
                label: Text(l10n.actionSyncNow),
              ),
              if (!state.online) ...[
                const SizedBox(height: 10),
                _OfflineHint(l10n.syncNeedsConnection),
              ],
              const SizedBox(height: 28),
              _SectionHeading(l10n.syncPushHeading),
              const SizedBox(height: 8),
              OutboxSection(
                entries: state.outbox,
                onApproveMember: (id) =>
                    context.read<SyncCubit>().approveMembers(entryId: id),
              ),
              if (state.hasPendingCollections) ...[
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: state.pushing || !state.online
                      ? null
                      : () => context.read<SyncCubit>().push(),
                  icon: state.pushing
                      ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Icon(Icons.cloud_upload_outlined),
                  label: Text(l10n.syncUploadNow),
                ),
              ],
              if (state.hasPendingMembers) ...[
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: state.approving || !state.online
                      ? null
                      : () => context.read<SyncCubit>().approveMembers(),
                  icon: state.approving
                      ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Icon(Icons.how_to_reg_outlined),
                  label: Text(l10n.syncApproveMembers),
                ),
              ],
              if (!state.online && state.outbox.any((e) => !e.isSynced)) ...[
                const SizedBox(height: 10),
                _OfflineHint(l10n.syncWorkSavedOffline),
              ],
              if ((state.lastPush?.sent ?? 0) > 0) ...[
                const SizedBox(height: 12),
                const _RefreshAfterUploadHint(),
              ],
              if ((state.lastApprove?.approved ?? 0) > 0) ...[
                const SizedBox(height: 12),
                _MembersApprovedHint(count: state.lastApprove!.approved),
              ],
              if (state.lastPush?.isBlockedByMissingRoute ?? false) ...[
                const SizedBox(height: 12),
                const _MissingRouteNotice(),
              ],
              if (state.awaitingEndpointCount > 0) ...[
                const SizedBox(height: 12),
                _AwaitingEndpointNotice(count: state.awaitingEndpointCount),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Runs the discovery resync, or explains why it must wait.
///
/// A field/CDO account's resync rewrites its member data, so it is refused while
/// collections or members are still queued.
Future<void> _syncNow(BuildContext context) async {
  final cubit = context.read<SyncCubit>();
  final blocked = await cubit.pull();
  if (blocked == null || !context.mounted) return;
  await _showUploadFirstDialog(context, cubit, blocked);
}

/// Downloads one register, or explains why it must wait.
///
/// Switching registers removes the previous one's data from the device, so if
/// that register still has collections or members queued, [SyncCubit.pullRegister]
/// refuses and we ask the officer to upload first.
Future<void> _syncRegister(BuildContext context, RegisterRow register) async {
  final cubit = context.read<SyncCubit>();
  final blocked = await cubit.pullRegister(register);
  if (blocked == null || !context.mounted) return;
  await _showUploadFirstDialog(context, cubit, blocked);
}

/// The "upload first" prompt.
///
/// The action runs the queue (collections, then member registrations); the
/// officer then taps Sync again.
Future<void> _showUploadFirstDialog(
    BuildContext context,
    SyncCubit cubit,
    RegisterPullBlocked blocked,
    ) async {
  final l10n = AppLocalizations.of(context);
  final name = blocked.registerName;

  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: Icon(Icons.cloud_upload_outlined, color: context.semantics.pending),
      title: Text(l10n.syncSwitchBlockedTitle),
      content: Text(
        name == null
            ? l10n.syncBlockedUploadFirstBody(blocked.pendingCount)
            : l10n.syncSwitchBlockedBody(name, blocked.pendingCount),
        style: const TextStyle(height: 1.45),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(l10n.actionCancel),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(dialogContext).pop();
            cubit.uploadPending();
          },
          child: Text(l10n.syncUploadNow),
        ),
      ],
    ),
  );
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      color: context.colors.onSurface,
    ),
  );
}

/// Every register on the device, always.
///
/// Progress is drawn **onto** these rows rather than replacing the list. An
/// earlier version swapped in a progress-only card, so refreshing one register
/// made the other four disappear until the app was restarted — the list looked
/// like it had lost data when nothing had happened to it.
///
/// The registers come from the database stream, so the list is whatever is
/// actually stored; a run in flight only changes how individual rows look.
class _RegisterList extends StatelessWidget {
  const _RegisterList({
    required this.registers,
    required this.progress,
    required this.online,
    required this.busy,
    required this.onRefresh,
  });

  final List<RegisterRow> registers;
  final SyncProgress? progress;
  final bool online;
  final bool busy;
  final ValueChanged<RegisterRow> onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    // Keyed by register so a single-register run decorates exactly one row and
    // a full run decorates all of them — same code path either way.
    final states = {
      for (final state in progress?.registers ?? const <RegisterSyncState>[])
        state.registerId: state,
    };

    // registerId 0 is the sentinel for "could not fetch the register list",
    // which is about the run as a whole, not any one register.
    final listFailure = states[0]?.failure;

    if (registers.isEmpty && listFailure == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            l10n.syncNeverSynced,
            style: TextStyle(color: context.colors.onSurfaceVariant),
          ),
        ),
      );
    }

    return Column(
      children: [
        if (listFailure != null) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.semantics.danger.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: context.semantics.danger.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.error_outline,
                  size: 18,
                  color: context.semantics.danger,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    listFailure.message,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (registers.isNotEmpty)
          Container(
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.colors.outlineVariant),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Column(
                children: [
                  for (final register in registers)
                    _RegisterRow(
                      register: register,
                      state: states[register.id],
                      online: online,
                      busy: busy,
                      onRefresh: () => onRefresh(register),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _RegisterRow extends StatelessWidget {
  const _RegisterRow({
    required this.register,
    required this.state,
    required this.online,
    required this.busy,
    required this.onRefresh,
  });

  final RegisterRow register;
  final RegisterSyncState? state;
  final bool online;
  final bool busy;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final outcome = state?.outcome;
    final downloading = outcome == RegisterSyncOutcome.downloading;

    final (String detail, Color? tone) = switch (outcome) {
      RegisterSyncOutcome.downloading => (
      l10n.syncDownloading,
      context.colors.primary,
      ),
      RegisterSyncOutcome.done => (
      '${state!.memberCount} members · ${state!.groupCount} groups',
      context.semantics.success,
      ),
    // Its own outcome, not a success: the server returns exactly this for an
    // unknown register id, so an empty result may mean a wrong id.
      RegisterSyncOutcome.empty => (l10n.syncCameBackEmpty, context.semantics.pending),
      RegisterSyncOutcome.failed => (
      state!.failure?.message ?? 'Failed',
      context.semantics.danger,
      ),
      _ => (
      register.lastSyncedAt == null
          ? l10n.syncNeverSynced
          : l10n.syncLastSynced(
        AppDate.displayDateTime(register.lastSyncedAt!),
      ),
      null,
      ),
    };

    // Collection and member entry only make sense once this register's data is
    // on the device, so the shortcuts appear under a synced register — and not
    // while it is being re-downloaded underneath them.
    final synced = register.lastSyncedAt != null && !downloading;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          title: Text(register.name),
          subtitle: Text(detail, style: TextStyle(color: tone, fontSize: 12.5)),
          trailing: downloading
              ? const SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
              : IconButton(
            onPressed: online && !busy ? onRefresh : null,
            tooltip: l10n.syncDownloadOneRegister,
            icon: Icon(
              register.lastSyncedAt == null
                  ? Icons.download_outlined
                  : Icons.refresh,
              color: online && !busy
                  ? context.colors.primary
                  : context.colors.onSurfaceVariant,
            ),
          ),
        ),
        if (synced)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: _RegisterAction(
                    icon: Icons.payments_outlined,
                    label: l10n.collectionTitle,
                    onPressed: () => context.pushNamed(
                      AppRoutes.collectionGroups.name,
                      pathParameters: {'registerId': '${register.id}'},
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _RegisterAction(
                    icon: Icons.person_add_alt_outlined,
                    label: l10n.dashboardMemberEntry,
                    onPressed: () =>
                        context.pushNamed(AppRoutes.memberEntry.name),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A small shortcut under a synced register.
class _RegisterAction extends StatelessWidget {
  const _RegisterAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Text(label, overflow: TextOverflow.ellipsis),
      style: OutlinedButton.styleFrom(
        visualDensity: VisualDensity.compact,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
        side: BorderSide(color: context.colors.outlineVariant),
      ),
    );
  }
}

/// A neutral explanation, not an error — being offline is the normal state.
class _OfflineHint extends StatelessWidget {
  const _OfflineHint(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(Icons.cloud_off_outlined, size: 15, color: context.semantics.offline),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          message,
          style: TextStyle(
            fontSize: 12,
            height: 1.4,
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ),
    ],
  );
}

/// Shown when a push failed because the endpoint does not exist.
///
/// Distinguished from a normal error deliberately: nothing is wrong with the
/// device or the officer's work, and their entries are still queued. Telling
/// them "upload failed" would invite them to re-enter collections that are
/// already safely stored.
class _MissingRouteNotice extends StatelessWidget {
  const _MissingRouteNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.semantics.pending.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: context.semantics.pending.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 20, color: context.semantics.pending),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              AppLocalizations.of(context).syncNoUploadEndpoint,
              style: TextStyle(
                fontSize: 13,
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Member registrations and loan proposals have no endpoint at all — not even
/// a documented one that 404s. They are held locally and reported separately
/// so an officer can see the work is safe rather than wondering why the queue
/// never empties.
class _AwaitingEndpointNotice extends StatelessWidget {
  const _AwaitingEndpointNotice({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.semantics.offline.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: context.semantics.offline.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.folder_outlined, size: 20, color: context.semantics.offline),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              AppLocalizations.of(context).syncAwaitingEndpoint(count),
              style: TextStyle(
                fontSize: 13,
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The outcome of the run that just finished.
///
/// Phrased from what actually ran, so a single-register refresh does not claim
/// a figure for the whole device — an officer who refreshed one register should
/// not read a total that includes four they did not touch.
class _RunSummary extends StatelessWidget {
  const _RunSummary({required this.progress});

  final SyncProgress progress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failed = progress.failed.length;
    final empty = progress.empties.length;
    final single = progress.registers.length == 1;

    final (Color color, IconData icon, String message) = switch ((
    failed,
    empty,
    )) {
      (0, 0) when single => (
      context.semantics.success,
      Icons.check_circle,
      l10n.syncRegistersUpdated(
        progress.registers.single.registerName,
        progress.totalMembers,
      ),
      ),
      (0, 0) => (
      context.semantics.success,
      Icons.check_circle,
      l10n.syncAllUpdated(progress.total, progress.totalMembers),
      ),
      (0, _) => (context.semantics.pending, Icons.info_outline, l10n.syncCameBackEmpty),
      _ => (
      context.semantics.pending,
      Icons.warning_amber_rounded,
      l10n.syncSomeFailed(progress.done, progress.total, failed),
      ),
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.35,
                fontWeight: FontWeight.w600,
                color: context.colors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Prompts a re-download once collections have been accepted.
///
/// The server's figures move the moment an upload lands — the dues this device
/// shows are now one payment out of date, and other officers or the branch
/// counter may have posted against the same members in the meantime.
///
/// It prompts rather than pulling automatically: a refresh costs ~664 KB per
/// register on mobile data, and the officer knows whether they are done for the
/// day or about to walk into another group.
class _RefreshAfterUploadHint extends StatelessWidget {
  const _RefreshAfterUploadHint();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.colors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: context.colors.primary.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.refresh, size: 18, color: context.colors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              AppLocalizations.of(context).syncRefreshAfterUpload,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.35,
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MembersApprovedHint extends StatelessWidget {
  const _MembersApprovedHint({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.semantics.success.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: context.semantics.success.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle_outline, size: 18, color: context.semantics.success),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              AppLocalizations.of(context).syncMembersApproved(count),
              style: TextStyle(
                fontSize: 12.5,
                height: 1.35,
                fontWeight: FontWeight.w600,
                color: context.colors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}


/// A field/CDO account's members are on the device, but there are no registers
/// to download one at a time. Neutral, not an error: nothing is missing — the
/// officer collects from the Collection screen, this just explains the absence
/// of a register list.
class _MembersSyncedNotice extends StatelessWidget {
  const _MembersSyncedNotice({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.colors.primary.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.people_alt_outlined,
            size: 20,
            color: context.colors.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.syncMembersSyncedNote(count),
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The account signed in successfully but has no registers behind it.
///
/// Deliberately not styled as an error: nothing is wrong with the device, the
/// connection, or anything the officer did, and retrying cannot help. Register
/// assignment happens at the branch, so the wording points them there rather
/// than leaving them tapping Sync.
class _NoRegistersNotice extends StatelessWidget {
  const _NoRegistersNotice();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.semantics.pending.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.semantics.pending.withValues(alpha: 0.28)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.folder_off_outlined,
            size: 20,
            color: context.semantics.pending,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.syncNoRegisters,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: context.colors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.syncNoRegistersDetail,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}