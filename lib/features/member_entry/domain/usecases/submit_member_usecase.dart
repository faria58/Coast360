import 'package:injectable/injectable.dart';

import '../../../../core/database/daos/outbox_edit.dart';
import '../../../../core/database/daos/submission_dao.dart';
import '../../../../core/database/tables/outbox_tables.dart';
import '../../../../core/services/working_date_service.dart';
import '../entities/member_entry_payload.dart';

/// What happened to a submitted member.
sealed class MemberSubmitResult {
  const MemberSubmitResult();
}

/// The server accepted the member.
class MemberCreated extends MemberSubmitResult {
  const MemberCreated(this.memberName);

  /// The name the server echoed back, or the officer's own entry if it sent
  /// none — the create response's shape has never been confirmed to always
  /// carry it.
  final String memberName;
}

/// The member is queued on this device.
/// The officer is told it is saved locally, exactly as with a collection.
class MemberQueuedLocally extends MemberSubmitResult {
  const MemberQueuedLocally();
}

/// The server refused the member and said why.
class MemberRejected extends MemberSubmitResult {
  const MemberRejected(this.message);

  final String message;
}

/// Editing a queued member, the queue entry was no longer waiting or failed —
/// it is being sent, already uploaded, or gone — so nothing was written.
class MemberQueueChangeRefused extends MemberSubmitResult {
  const MemberQueueChangeRefused(this.outcome);

  final EditOutcome outcome;
}

/// Submits a member by queueing into the local outbox.
///
/// Offline-first: saving a member never touches the network from the entry
/// screen, exactly like saving a collection.
@lazySingleton
class SubmitMemberUsecase {
  const SubmitMemberUsecase(this._submissions, this._workingDate);

  final SubmissionDao _submissions;
  final WorkingDateService _workingDate;

  /// [outboxId] marks an edit of a member already waiting in the queue (from
  /// the Sync screen). The queue entry is rewritten in place rather than a
  /// second one being enqueued, which would submit the member twice. When the
  /// entry is no longer editable the result is [MemberQueueChangeRefused].
  Future<MemberSubmitResult> call(
    MemberEntryPayload payload, {
    int? outboxId,
  }) async {
    if (outboxId != null) {
      final outcome = await _submissions.replaceQueuedPayload(
        outboxId,
        payload.toJson(),
      );
      return outcome == EditOutcome.done
          ? const MemberQueuedLocally()
          : MemberQueueChangeRefused(outcome);
    }

    await _submissions.enqueue(
      type: OutboxType.memberEntry,
      // The officer's chosen working date, not the device clock — the same rule
      // collections follow, so a queued member files under the day it was
      // entered rather than the day the device thinks it is.
      workingDate: _workingDate.current,
      payload: payload.toJson(),
    );
    return const MemberQueuedLocally();
  }
}
