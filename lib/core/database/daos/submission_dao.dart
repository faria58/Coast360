import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import '../app_database.dart';
import '../tables/outbox_tables.dart';

import 'outbox_edit.dart';

part 'submission_dao.g.dart';

/// Queues member registrations and loan proposals.
///
/// Both are stored as the form's own JSON and held as `pending`.
///
/// * **Member entries** have live endpoints (`member/checker` →
///   `member/Create`) and are queued only when submitting failed for a
///   retryable reason. **Nothing sends them automatically yet** — the push
///   drains collections only — so a queued member waits until it is edited
///   and saved again from the Sync screen (TASK-003 §8 SP-1).
/// * **Loan proposals** have no endpoint at all, so they stay queued until the
///   vendor supplies one.
///
/// Either kind can be deleted, and a member entry edited, while it is waiting
/// or failed.
@lazySingleton
@DriftAccessor(tables: [OutboxEntries])
class SubmissionDao extends DatabaseAccessor<AppDatabase>
    with _$SubmissionDaoMixin {
  SubmissionDao(super.db);

  static const _uuid = Uuid();

  Future<int> enqueue({
    required OutboxType type,
    required Map<String, dynamic> payload,
    required DateTime workingDate,
  }) {
    assert(
      type != OutboxType.collection,
      'Collections go through CollectionDao, which also writes the daily-sheet '
      'record in the same transaction.',
    );

    return into(outboxEntries).insert(
      OutboxEntriesCompanion.insert(
        type: type,
        payloadJson: jsonEncode(payload),
        idempotencyKey: _uuid.v4(),
        createdAt: DateTime.now(),
        workingDate: workingDate,
      ),
    );
  }

  /// One queued entry, or null when it is gone.
  Future<OutboxRow?> queuedById(int id) =>
      (select(outboxEntries)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Replaces a queued member entry or loan proposal's payload **in place** —
  /// same id, idempotency key, creation time and working date, so the entry
  /// keeps its place in the queue. A `failed` entry goes back to `pending`.
  /// Refused for an entry sending or uploaded; the status is re-read inside the
  /// transaction.
  Future<EditOutcome> replaceQueuedPayload(
    int id,
    Map<String, dynamic> payload,
  ) {
    return transaction(() async {
      final row = await (select(
        outboxEntries,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      final blocked = editBlockedBy(row);
      if (blocked != null) return blocked;
      await (update(outboxEntries)..where((t) => t.id.equals(id))).write(
        OutboxEntriesCompanion(
          payloadJson: Value(jsonEncode(payload)),
          status: const Value(OutboxStatus.pending),
          lastError: const Value(null),
        ),
      );
      return EditOutcome.done;
    });
  }

  /// Removes a queued member entry or loan proposal. Refused for an entry
  /// sending or uploaded; the status is re-read inside the transaction.
  Future<EditOutcome> deleteQueued(int id) {
    return transaction(() async {
      final row = await (select(
        outboxEntries,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      final blocked = editBlockedBy(row);
      if (blocked != null) return blocked;
      await (delete(outboxEntries)..where((t) => t.id.equals(id))).go();
      return EditOutcome.done;
    });
  }

  Stream<List<OutboxRow>> watchByType(OutboxType type) =>
      (select(outboxEntries)
            ..where((t) => t.type.equalsValue(type))
            ..orderBy([
              (t) => OrderingTerm(
                expression: t.createdAt,
                mode: OrderingMode.desc,
              ),
            ]))
          .watch();

  Future<int> countByType(OutboxType type) async {
    final count = outboxEntries.id.count();
    final query = selectOnly(outboxEntries)
      ..addColumns([count])
      ..where(outboxEntries.type.equalsValue(type));
    return (await query.map((row) => row.read(count)).getSingle()) ?? 0;
  }
}
