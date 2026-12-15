import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/l10n/app_localizations.dart';
import '../../../../config/router/router.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/database/daos/collection_dao.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/outbox_tables.dart';
import '../../../../core/utils/app_date.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../collection/presentation/cubit/collection_sheet_cubit.dart';
import '../../../collection/presentation/widgets/member_collection_detail_sheet.dart';
import '../../domain/usecases/edit_queued_entry_usecase.dart';

/// Shows exactly what a queued entry will send.
///
/// An officer holding cash that has not reached the server needs to be able to
/// check it — against their paper register, or reading it out to a supervisor.
/// A queue that only says "1 pending" cannot answer "pending *what*".
///
/// The amounts are broken out line by line rather than shown as a single total,
/// so each figure can be checked against the paper register.
///
/// The working date appears in both forms — what the officer chose, and the
/// ISO 8601 value that goes on the wire — because the date format is the one
/// part of the upload contract the server has already rejected once (the
/// spec's `MM/dd/yyyy`, 06 Oct 2026).
///
/// Work the server has not taken yet — waiting, or failed — can be edited or
/// deleted from here through [editor]. The sheet is a modal route outside the
/// Sync screen's providers, which is why the editor is handed in.
Future<void> showOutboxDetailSheet(
  BuildContext context,
  OutboxEntryView view, {
  required QueuedEntryEditor editor,
  VoidCallback? onApprove,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => OutboxDetailSheet(
      view: view,
      editor: editor,
      onApprove: onApprove,
    ),
  );
}

class OutboxDetailSheet extends StatelessWidget {
  const OutboxDetailSheet({
    super.key,
    required this.view,
    required this.editor,
    this.onApprove,
  });

  final OutboxEntryView view;
  final QueuedEntryEditor editor;
  final VoidCallback? onApprove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final entry = view.entry;
    final record = view.record;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.92,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          _StatusBanner(entry: entry),
          const SizedBox(height: 18),

          Text(
            view.title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          if (view.member != null || view.group != null) ...[
            const SizedBox(height: 3),
            Text(
              [
                if (view.member != null) view.member!.code,
                if (view.group != null) view.group!.name,
              ].join(' · '),
              style: TextStyle(
                fontSize: 12.5,
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],

          const SizedBox(height: 22),
          _SectionLabel(l10n.outboxWhatWillBeSent),
          const SizedBox(height: 10),

          if (record != null) ...[
            // Broken out line by line so the officer can tick each figure
            // against the register rather than trusting one total.
            if (record.compulsorySaving > 0)
              _AmountRow(
                label: l10n.collectionCompulsorySaving,
                amount: record.compulsorySaving,
              ),
            if (record.voluntarySaving > 0)
              _AmountRow(
                label: l10n.collectionVoluntarySaving,
                amount: record.voluntarySaving,
              ),
            if (record.loanAmount > 0)
              _AmountRow(label: l10n.collectionLoan, amount: record.loanAmount),
            if (record.termSavingAmount > 0)
              _AmountRow(
                label: '${l10n.collectionDps} / ${l10n.collectionFdr}',
                amount: record.termSavingAmount,
              ),
            const Divider(height: 24),
            _AmountRow(
              label: l10n.collectionTotal,
              amount: record.totalAmount,
              emphasise: true,
            ),
          ] else if (entry.type == OutboxType.memberEntry) ...[
            Builder(
              builder: (context) {
                final payload = _decodePayload(entry.payloadJson);
                final father = payload['fatherName']?.toString().trim();
                final mother = payload['motherName']?.toString().trim();
                final mobile = (payload['mobileNumber'] ?? payload['contactNoOwn'])?.toString().trim();
                final nid = (payload['nationalId'] ?? payload['smartCard'])?.toString().trim();

                return Column(
                  children: [
                    if (father != null && father.isNotEmpty)
                      _InfoRow(label: l10n.formFatherName, value: father),
                    if (mother != null && mother.isNotEmpty)
                      _InfoRow(label: l10n.formMotherName, value: mother),
                    if (mobile != null && mobile.isNotEmpty)
                      _InfoRow(label: l10n.memberMobileNumber, value: mobile),
                    if (nid != null && nid.isNotEmpty)
                      _InfoRow(label: l10n.formNid, value: nid),
                  ],
                );
              },
            ),
          ] else
            Text(
              l10n.outboxNoAmount,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: context.colors.onSurfaceVariant,
              ),
            ),

          const SizedBox(height: 24),
          _SectionLabel(l10n.outboxDetails),
          const SizedBox(height: 10),
          _InfoRow(
            label: l10n.workingDate,
            value: AppDate.display(entry.workingDate),
          ),
          _InfoRow(
            label: l10n.outboxSentToServerAs,
            // Shown because this is the unverified part of the contract — if
            // the server rejects a batch on date format, this is the value in
            // question.
            value: AppDate.request(entry.workingDate),
          ),
          _InfoRow(
            label: l10n.outboxRecorded,
            value: AppDate.displayDateTime(entry.createdAt),
          ),
          _InfoRow(
            label: l10n.outboxAttempts(entry.attempts),
            value: '${entry.attempts}',
          ),
          if (entry.lastError != null)
            _InfoRow(
              label: l10n.outboxLastError,
              value: entry.lastError!,
              tone: context.semantics.danger,
            ),
          const SizedBox(height: 20),
          _EntryActions(view: view, editor: editor),
          if (!view.isSynced &&
              view.entry.type == OutboxType.memberEntry &&
              onApprove != null) ...[
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                onApprove!();
              },
              icon: const Icon(Icons.how_to_reg_outlined),
              label: Text(l10n.syncApproveMembers),
            ),
          ],
        ],
      ),
    );
  }

  static Map<String, dynamic> _decodePayload(String raw) {
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : const {};
    } catch (_) {
      return const {};
    }
  }
}

/// Edit and Delete for work the server has not taken; for anything else, the
/// reason it can no longer change.
class _EntryActions extends StatefulWidget {
  const _EntryActions({required this.view, required this.editor});

  final OutboxEntryView view;
  final QueuedEntryEditor editor;

  @override
  State<_EntryActions> createState() => _EntryActionsState();
}

class _EntryActionsState extends State<_EntryActions> {
  bool _busy = false;

  OutboxEntryView get _view => widget.view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final entry = _view.entry;

    if (!_view.isEditable) {
      return _Note(
        entry.status == OutboxStatus.inFlight
            ? l10n.outboxCannotChangeSending
            : l10n.outboxCannotChangeUploaded,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (entry.attempts > 0) ...[
          _Note(l10n.outboxMayHaveReached(entry.attempts), warn: true),
          const SizedBox(height: 12),
        ],
        // Stacked rather than side by side: at a large font scale on a narrow
        // phone two labelled buttons do not fit on one line.
        FilledButton.icon(
          onPressed: _busy ? null : _edit,
          icon: const Icon(Icons.edit_outlined),
          label: Text(l10n.outboxEdit),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _busy ? null : _delete,
          icon: const Icon(Icons.delete_outline),
          label: Text(l10n.outboxDelete),
        ),
      ],
    );
  }

  /// A collection edits in place over the Sync screen; a new member and a
  /// loan proposal open their own full form, which saves back over the entry.
  Future<void> _edit() => switch (_view.entry.type) {
    OutboxType.collection => _editCollection(),
    OutboxType.memberEntry => _openForm(AppRoutes.memberEntry),
    OutboxType.loanProposal => _openForm(AppRoutes.loanProposal),
  };

  Future<void> _editCollection() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _busy = true);
    final loaded = await widget.editor.loadForEdit(_view);
    if (!mounted) return;
    setState(() => _busy = false);

    switch (loaded) {
      case NotEditableCollection(:final reason):
        messenger.showSnackBar(
          SnackBar(content: Text(_reasonText(l10n, reason))),
        );
      case EditableCollection(:final member, :final queued):
        final row = await showModalBottomSheet<RowEntry>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          backgroundColor: context.colors.surfaceContainer,
          builder: (_) =>
              MemberCollectionDetailSheet(entry: member, queued: queued),
        );
        if (row == null || !mounted) return;

        final outcome = await widget.editor.saveEdit(_view, queued, row);
        navigator.pop();
        messenger.showSnackBar(
          SnackBar(
            content: Text(_outcomeText(l10n, outcome, l10n.outboxEditSaved)),
          ),
        );
    }
  }

  Future<void> _openForm(AppRoutes route) async {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    await router.pushNamed(
      route.name,
      queryParameters: {'outboxId': '${_view.entry.id}'},
    );
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.outboxDeleteConfirmTitle),
        content: Text(
          _view.isCollection
              ? l10n.outboxDeleteConfirmCollection(
                  _view.title,
                  AppDate.display(_view.entry.workingDate),
                )
              : l10n.outboxDeleteConfirmOther,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.outboxDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    final outcome = await widget.editor.deleteEntry(_view);
    if (!mounted) return;
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(content: Text(_outcomeText(l10n, outcome, l10n.outboxDeleted))),
    );
  }

  static String _reasonText(AppLocalizations l10n, NotEditableReason reason) =>
      switch (reason) {
        NotEditableReason.sending => l10n.outboxCannotChangeSending,
        NotEditableReason.uploaded => l10n.outboxCannotChangeUploaded,
        NotEditableReason.dataMissing => l10n.outboxMemberMissing,
        NotEditableReason.unreadable => l10n.outboxCannotRead,
      };

  /// What the officer is told once the DAO answers. Refusals happen when the
  /// push picked the entry up between opening the sheet and confirming.
  static String _outcomeText(
    AppLocalizations l10n,
    EditOutcome outcome,
    String done,
  ) => switch (outcome) {
    EditOutcome.done => done,
    EditOutcome.sending => l10n.outboxCannotChangeSending,
    EditOutcome.uploaded => l10n.outboxCannotChangeUploaded,
    EditOutcome.missing => l10n.outboxDeleted,
  };
}

/// A short explanatory line in the action area.
class _Note extends StatelessWidget {
  const _Note(this.text, {this.warn = false});

  final String text;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    final color = warn ? context.semantics.pending : context.colors.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12.5,
          height: 1.35,
          color: context.colors.onSurface,
        ),
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.entry});

  final OutboxRow entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (
      Color color,
      IconData icon,
      String title,
      String detail,
    ) = switch (entry.status) {
      OutboxStatus.pending => (
        context.semantics.pending,
        Icons.schedule,
        l10n.outboxWaitingGroup,
        l10n.outboxWaitingDetail,
      ),
      OutboxStatus.inFlight => (
        context.colors.primary,
        Icons.upload_outlined,
        l10n.outboxSending,
        l10n.outboxSendingDetail,
      ),
      OutboxStatus.synced => (
        context.semantics.success,
        Icons.check_circle,
        l10n.outboxUploadedGroup,
        l10n.outboxUploadedDetail,
      ),
      OutboxStatus.failed => (
        context.semantics.danger,
        Icons.error_outline,
        l10n.outboxFailedGroup,
        entry.lastError ?? l10n.outboxFailedDetail,
      ),
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  detail,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.35,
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

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.amount,
    this.emphasise = false,
  });

  final String label;
  final double amount;
  final bool emphasise;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    // Side by side when they fit; otherwise the amount drops below its label.
    // Amounts are never shortened, so on a 320px phone at a large font scale
    // a five-figure total can need the whole line to itself.
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 2,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: emphasise ? 15 : 13.5,
            fontWeight: emphasise ? FontWeight.w700 : FontWeight.w500,
            color: context.colors.onSurface,
          ),
        ),
        MoneyText(
          amount,
          tone: emphasise ? MoneyTone.received : MoneyTone.plain,
          style: TextStyle(fontSize: emphasise ? 17 : 14),
        ),
      ],
    ),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.tone});

  final String label;
  final String value;
  final Color? tone;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: tone ?? context.colors.onSurface,
            ),
          ),
        ),
      ],
    ),
  );
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontSize: 11.5,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.5,
      color: context.colors.onSurfaceVariant,
    ),
  );
}
