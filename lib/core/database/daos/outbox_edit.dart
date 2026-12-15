import '../app_database.dart';
import '../tables/outbox_tables.dart';

/// What happened when an officer tried to change or remove a queued entry.
enum EditOutcome {
  /// The change was written.
  done,

  /// The entry is being sent right now. Changing it could leave the device
  /// and the server disagreeing about a request already on the wire.
  sending,

  /// The server already has it; the device copy is history.
  uploaded,

  /// The entry no longer exists — removed by another action meanwhile.
  missing,
}

/// Why a queued entry may not be changed, or null when it may.
///
/// Only work the server has not taken can change: `pending` (waiting) and
/// `failed` (rejected). Kept in one place so the DAOs, the use case and the
/// detail sheet cannot disagree about it.
EditOutcome? editBlockedBy(OutboxRow? row) => switch (row?.status) {
  null => EditOutcome.missing,
  OutboxStatus.inFlight => EditOutcome.sending,
  OutboxStatus.synced => EditOutcome.uploaded,
  OutboxStatus.pending || OutboxStatus.failed => null,
};
