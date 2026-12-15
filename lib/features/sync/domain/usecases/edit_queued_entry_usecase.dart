import 'dart:convert';

import 'package:injectable/injectable.dart';

import '../../../../core/database/daos/collection_dao.dart';
import '../../../../core/database/daos/submission_dao.dart';
import '../../../../core/database/daos/sync_dao.dart';
import '../../../../core/database/tables/outbox_tables.dart';
import '../../../collection/domain/entities/collection_payload.dart';
import '../../../collection/domain/entities/member_collection_form.dart';
import '../../../collection/presentation/cubit/collection_sheet_cubit.dart';

/// Why a queued collection cannot be opened for editing.
enum NotEditableReason {
  /// Being sent, or already uploaded — see [EditOutcome].
  sending,
  uploaded,

  /// A re-sync removed the member, or a loan or DPS the queued request names.
  /// The form could not show those lines, so editing would silently drop them.
  dataMissing,

  /// The queued request could not be read back.
  unreadable,
}

/// What the edit form needs, or why it cannot open.
sealed class QueuedCollectionEdit {
  const QueuedCollectionEdit();
}

class EditableCollection extends QueuedCollectionEdit {
  const EditableCollection({required this.member, required this.queued});

  /// The member as the collection form needs them, from current synced data.
  final SheetMember member;

  /// What is queued — every entered figure in the form comes from this.
  final CollectionPayload queued;
}

class NotEditableCollection extends QueuedCollectionEdit {
  const NotEditableCollection(this.reason);

  final NotEditableReason reason;
}

/// What the Sync screen's detail sheet needs to change the queue.
///
/// An interface so the sheet can be tested without a whole sync cubit;
/// `SyncCubit` implements it by delegating to [EditQueuedEntryUsecase].
abstract interface class QueuedEntryEditor {
  Future<QueuedCollectionEdit> loadForEdit(OutboxEntryView view);

  Future<EditOutcome> saveEdit(
    OutboxEntryView view,
    CollectionPayload original,
    RowEntry row,
  );

  Future<EditOutcome> deleteEntry(OutboxEntryView view);
}

/// Changes and removes work still waiting in the upload queue.
///
/// Every operation is local: it rewrites what is queued and never touches the
/// network. The DAOs re-check the entry's status inside their transactions, so
/// an entry the push picks up between opening and saving is refused, not
/// changed under it.
@injectable
class EditQueuedEntryUsecase {
  const EditQueuedEntryUsecase(
    this._collections,
    this._submissions,
    this._sync,
  );

  final CollectionDao _collections;
  final SubmissionDao _submissions;
  final SyncDao _sync;

  /// Loads a queued collection for the edit form.
  Future<QueuedCollectionEdit> loadCollection(OutboxEntryView view) async {
    switch (editBlockedBy(view.entry)) {
      case EditOutcome.sending:
        return const NotEditableCollection(NotEditableReason.sending);
      case EditOutcome.uploaded:
        return const NotEditableCollection(NotEditableReason.uploaded);
      case EditOutcome.missing || EditOutcome.done:
        return const NotEditableCollection(NotEditableReason.unreadable);
      case null:
        break;
    }

    final queued = _decode(view);
    if (queued == null) {
      return const NotEditableCollection(NotEditableReason.unreadable);
    }

    final member = view.member;
    if (member == null) {
      return const NotEditableCollection(NotEditableReason.dataMissing);
    }

    final loans = await _sync.loansFor(member.id);
    final terms = await _sync.termSavingsFor(member.id);

    // Every loan and DPS the queue names must still be a line the form can
    // show — a loan now overpaid is a credit note, not a line.
    final loanLines = {
      for (final l in loans)
        if (l.due >= 0) l.summaryId,
    };
    final dpsLines = {for (final h in dpsHoldings(terms)) h.summaryId};
    final missing =
        queued.loans.any((l) => !loanLines.contains(l.loanSummaryId)) ||
        queued.dps.any((d) => !dpsLines.contains(d.summaryId));
    if (missing) {
      return const NotEditableCollection(NotEditableReason.dataMissing);
    }

    return EditableCollection(
      member: SheetMember(
        member: member,
        loans: loans,
        termSavings: terms,
        collection: view.record,
      ),
      queued: queued,
    );
  }

  /// Saves the officer's corrected figures over the queued collection.
  ///
  /// The request keeps the queued office, group, summary ids, collection type
  /// and — above all — the entry's own working date: an edit of yesterday's
  /// collection stays yesterday's.
  Future<EditOutcome> saveCollection(
    OutboxEntryView view,
    CollectionPayload original,
    RowEntry row,
  ) {
    return _collections.replaceQueuedCollection(
      outboxId: view.entry.id,
      payload: buildCollectionPayload(
        row: row,
        officeId: original.officeId,
        groupId: original.groupId,
        memberId: original.memberId,
        transactionDate: view.entry.workingDate,
        compulsorySummaryId: original.compulsorySavingSummaryId,
        voluntarySummaryId: original.volunteerSavingSummaryId,
        collectionType: original.collectionType,
      ),
    );
  }

  /// Removes a queued entry of any type. A collection takes its daily-sheet
  /// record with it, so the member shows as not collected again.
  Future<EditOutcome> delete(OutboxEntryView view) =>
      view.entry.type == OutboxType.collection
      ? _collections.deleteQueuedCollection(view.entry.id)
      : _submissions.deleteQueued(view.entry.id);

  static CollectionPayload? _decode(OutboxEntryView view) {
    try {
      return CollectionPayload.fromJson(
        jsonDecode(view.entry.payloadJson) as Map<String, dynamic>,
        transactionDate: view.entry.workingDate,
      );
    } catch (_) {
      return null;
    }
  }
}
