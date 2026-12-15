import 'package:flutter/material.dart';

import '../../../../config/l10n/app_localizations.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/database/tables/outbox_tables.dart';
import '../../../../core/widgets/money_text.dart';
import '../cubit/collection_sheet_cubit.dart';
import 'member_collection_detail_sheet.dart';

/// One member on the group's member list.
///
/// Read-only: name, code, and what is owed (or what was taken today). Tapping
/// the row opens the member's collection form ([MemberCollectionDetailSheet]),
/// which is the only place an amount is entered. Nothing is recorded until the
/// officer saves that form — a row scrolled past never becomes a visit.
class MemberCollectionRow extends StatelessWidget {
  const MemberCollectionRow({
    super.key,
    required this.entry,
    required this.onCommit,
  });

  final SheetMember entry;

  /// Called with what the officer saved on the form.
  final void Function(RowEntry) onCommit;

  Future<void> _open(BuildContext context) async {
    final result = await showModalBottomSheet<RowEntry>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.colors.surfaceContainer,
      builder: (_) => MemberCollectionDetailSheet(entry: entry),
    );
    if (result != null) onCommit(result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final collected = entry.isCollected;

    return Material(
      color: collected
          ? context.semantics.success.withValues(alpha: 0.04)
          : context.colors.surface,
      child: InkWell(
        onTap: () => _open(context),
        child: Container(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: context.colors.outlineVariant)),
          ),
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          child: Row(
            children: [
              if (collected) ...[
                Icon(
                  _uploadState(context, l10n, entry.uploadStatus).icon,
                  size: 18,
                  color: _uploadState(context, l10n, entry.uploadStatus).color,
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.member.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: context.colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    _Subtitle(entry: entry, collected: collected),
                  ],
                ),
              ),
              // A cue, not a separate target: the whole row opens the form.
              Tooltip(
                message: collected
                    ? l10n.rowTapToEdit
                    : l10n.collectionTapToCollect,
                child: Icon(
                  Icons.chevron_right,
                  size: 22,
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Subtitle extends StatelessWidget {
  const _Subtitle({required this.entry, required this.collected});

  final SheetMember entry;
  final bool collected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    // Wrap, not Row: MoneyText never truncates by design — an abbreviated
    // amount is worse than a wrapped one — so the line has to be able to flow
    // onto a second line rather than overflow at a large font scale.
    return Wrap(
      spacing: 6,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          entry.member.code,
          style: TextStyle(fontSize: 11.5, color: context.colors.onSurfaceVariant),
        ),
        if (collected) ...[
          Text(
            _uploadState(context, l10n, entry.uploadStatus).label,
            style: TextStyle(
              fontSize: 11.5,
              color: _uploadState(context, l10n, entry.uploadStatus).color,
            ),
          ),
          MoneyText(
            entry.collection!.totalAmount,
            tone: MoneyTone.received,
            style: const TextStyle(fontSize: 11.5),
          ),
        ] else ...[
          Text(
            l10n.collectionDue,
            style: TextStyle(fontSize: 11.5, color: context.colors.onSurfaceVariant),
          ),
          MoneyText(
            entry.totalDue,
            tone: MoneyTone.due,
            style: const TextStyle(fontSize: 11.5),
          ),
        ],
        if (entry.hasCredit)
          Icon(Icons.info_outline, size: 12, color: context.semantics.pending),
      ],
    );
  }
}

/// How a collected member's row reads, from where its collection is in the
/// upload queue. Only work still on the device reaches the row as collected —
/// an uploaded collection is dropped by the cubit and the member shows their
/// server figures again — so `synced` is listed only to keep this total.
({String label, Color color, IconData icon}) _uploadState(
  BuildContext context,
  AppLocalizations l10n,
  OutboxStatus? status,
) => switch (status) {
  OutboxStatus.synced => (
    label: l10n.outboxUploadedGroup,
    color: context.semantics.success,
    icon: Icons.cloud_done_outlined,
  ),
  OutboxStatus.inFlight => (
    label: l10n.outboxSending,
    color: context.colors.primary,
    icon: Icons.cloud_upload_outlined,
  ),
  OutboxStatus.failed => (
    label: l10n.outboxFailedGroup,
    color: context.semantics.danger,
    icon: Icons.error_outline,
  ),
  // Waiting, or a record whose queue entry is gone: still only on the device.
  OutboxStatus.pending || null => (
    label: l10n.collectionMemberStateQueued,
    color: context.semantics.pending,
    icon: Icons.check_circle_outline,
  ),
};
