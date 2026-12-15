import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/l10n/app_localizations.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/database/daos/collection_dao.dart';
import '../../../../core/database/tables/outbox_tables.dart';
import '../../../../core/utils/app_date.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/money_text.dart';
import '../cubit/sync_cubit.dart';
import 'outbox_detail_sheet.dart';

/// The upload queue, read **group by group**.
///
/// An officer works a route one group at a time, so that is how the queue is
/// laid out: a card per group, and under it the group's collections and its new
/// members, separated the way the field book separates them. A different group
/// gets its own card — so "what is still sitting on my device for Sonarpara?"
/// is answerable by scrolling to one card rather than trawling a flat list.
///
/// Within a card, work that needs a decision (failed) comes first, then what is
/// still waiting, then what has uploaded.
class OutboxSection extends StatelessWidget {
  const OutboxSection({
    super.key,
    required this.entries,
    this.onApproveMember,
  });

  final List<OutboxEntryView> entries;
  final ValueChanged<int>? onApproveMember;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (entries.isEmpty) return const _EmptyQueue();

    // Preserve the DAO's newest-first order, and the first appearance of each
    // group, so the cards do not reshuffle as entries upload.
    final byGroup = <String, List<OutboxEntryView>>{};
    for (final view in entries) {
      byGroup.putIfAbsent(view.groupName, () => []).add(view);
    }

    final groups = byGroup.entries.toList();

    return Column(
      children: [
        for (var i = 0; i < groups.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          _GroupSection(
            name: groups[i].key.isEmpty ? l10n.outboxUngrouped : groups[i].key,
            entries: groups[i].value,
            onApproveMember: onApproveMember,
          ),
        ],
      ],
    );
  }
}

class _GroupSection extends StatefulWidget {
  const _GroupSection({
    required this.name,
    required this.entries,
    this.onApproveMember,
  });

  final String name;
  final List<OutboxEntryView> entries;
  final ValueChanged<int>? onApproveMember;

  @override
  State<_GroupSection> createState() => _GroupSectionState();
}

class _GroupSectionState extends State<_GroupSection> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final collections = _ordered(widget.entries.where((e) => e.isCollection));
    final members = _ordered(widget.entries.where((e) => !e.isCollection));
    final total = widget.entries.fold<double>(0, (sum, e) => sum + (e.amount ?? 0));

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
              child: Row(
                children: [
                  Icon(
                    Icons.groups_outlined,
                    size: 18,
                    color: context.colors.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.texts.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: context.colors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          l10n.outboxEntries(widget.entries.length),
                          style: context.texts.labelSmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (total > 0)
                    MoneyText(total, style: const TextStyle(fontSize: 14)),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: context.colors.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            if (collections.isNotEmpty) ...[
              _SubHeader(
                icon: Icons.payments_outlined,
                label: l10n.outboxSectionCollections,
                count: collections.length,
              ),
              for (final entry in collections)
                _EntryRow(view: entry, onApproveMember: widget.onApproveMember),
            ],
            if (members.isNotEmpty) ...[
              _SubHeader(
                icon: Icons.person_add_alt_1_outlined,
                label: l10n.outboxSectionMembers,
                count: members.length,
              ),
              for (final entry in members)
                _EntryRow(view: entry, onApproveMember: widget.onApproveMember),
            ],
            const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }

  /// Failed first, then still-waiting, then uploaded — each keeping the queue's
  /// own order. Stable on purpose: entries must not reshuffle as they upload.
  static List<OutboxEntryView> _ordered(Iterable<OutboxEntryView> items) => [
    ...items.where((e) => e.hasFailed),
    ...items.where((e) => e.isWaiting),
    ...items.where((e) => e.isSynced),
  ];
}

/// The "Collections" / "Members" divider inside a group card.
class _SubHeader extends StatelessWidget {
  const _SubHeader({
    required this.icon,
    required this.label,
    required this.count,
  });

  final IconData icon;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: context.colors.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: context.texts.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: color,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$count',
            style: context.texts.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.view, this.onApproveMember});

  final OutboxEntryView view;
  final ValueChanged<int>? onApproveMember;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final entry = view.entry;
    final amount = view.amount;

    final (Color color, String state) = switch (entry.status) {
      OutboxStatus.pending => (context.semantics.pending, l10n.outboxWaitingGroup),
      OutboxStatus.inFlight => (context.colors.primary, l10n.outboxSending),
      OutboxStatus.synced => (context.semantics.success, l10n.outboxUploadedGroup),
      OutboxStatus.failed => (
        context.semantics.danger,
        entry.lastError ?? l10n.outboxFailedGroup,
      ),
    };

    // The type is named by the sub-header above, so the row carries the member
    // code and the date only.
    final subtitle = [
      if (view.member != null) view.member!.code,
      AppDate.display(entry.workingDate),
    ].join(' · ');

    return InkWell(
      onTap: () => showOutboxDetailSheet(
        context,
        view,
        editor: context.read<SyncCubit>(),
        onApprove: onApproveMember != null
            ? () => onApproveMember!(entry.id)
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          children: [
            Container(
              height: 8,
              width: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    view.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.texts.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: context.colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.texts.labelSmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  if (entry.status == OutboxStatus.failed ||
                      entry.attempts > 0) ...[
                    const SizedBox(height: 3),
                    Text(
                      entry.attempts > 0
                          ? '$state · ${l10n.outboxAttempts(entry.attempts)}'
                          : state,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.texts.labelSmall?.copyWith(color: color),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (amount != null)
                  MoneyText(
                    amount,
                    tone: view.isSynced ? MoneyTone.received : MoneyTone.plain,
                    style: const TextStyle(fontSize: 14),
                  ),
                const SizedBox(height: 2),
                Icon(
                  Icons.chevron_right,
                  size: 16,
                  color: context.colors.onSurfaceVariant,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyQueue extends StatelessWidget {
  const _EmptyQueue();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: context.colors.outlineVariant),
    ),
    child: Row(
      children: [
        Icon(Icons.check_circle_outline, color: context.semantics.success),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            AppLocalizations.of(context).syncNothingWaiting,
            style: context.texts.bodySmall?.copyWith(
              height: 1.35,
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    ),
  );
}
