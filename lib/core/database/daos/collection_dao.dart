import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import '../../../features/collection/domain/entities/collection_payload.dart';
import '../app_database.dart';
import '../tables/outbox_tables.dart';
import '../tables/sync_tables.dart';
import 'outbox_edit.dart';

export 'outbox_edit.dart';

part 'collection_dao.g.dart';

/// Thrown by [CollectionDao.saveCollection] when the member's existing entry
/// for that date is being sent right now. Replacing it would delete a request
/// already on the wire and lose track of whether it landed.
class CollectionBeingSent implements Exception {
  const CollectionBeingSent();
}

/// A member's collection status for the working date.
class MemberCollectionStatus {
  const MemberCollectionStatus({required this.record, required this.outbox});

  final CollectionRow record;
  final OutboxRow? outbox;

  bool get isSynced => outbox?.status == OutboxStatus.synced;
  bool get hasFailed => outbox?.status == OutboxStatus.failed;
}

@lazySingleton
@DriftAccessor(tables: [OutboxEntries, CollectionRecords, Members, Groups])
class CollectionDao extends DatabaseAccessor<AppDatabase>
    with _$CollectionDaoMixin {
  CollectionDao(super.db);

  static const _uuid = Uuid();

  /// Commits a collection locally. **This is the operation that must never fail
  /// for network reasons.**
  ///
  /// The outbox row and the domain record are written in one transaction, so
  /// the two can never disagree: there is no state where an officer's cash is
  /// recorded but not queued, or queued but not visible on the daily sheet.
  ///
  /// Re-saving the same member on the same working date replaces the previous
  /// record rather than adding a second one — a corrected amount is an edit of
  /// today's visit, not a second visit. The old outbox entry is removed with it
  /// so a superseded figure cannot still be in flight.
  ///
  /// Throws [CollectionBeingSent], writing nothing, if that old entry is being
  /// sent at this moment.
  Future<int> saveCollection({
    required CollectionPayload payload,
    required int registerId,
  }) {
    return transaction(() async {
      final existing =
          await (select(collectionRecords)..where(
                (t) =>
                    t.memberId.equals(payload.memberId) &
                    t.workingDate.equals(payload.transactionDate),
              ))
              .getSingleOrNull();

      if (existing != null) {
        final priorOutboxId = existing.outboxId;
        if (priorOutboxId != null) {
          final prior = await (select(
            outboxEntries,
          )..where((t) => t.id.equals(priorOutboxId))).getSingleOrNull();
          if (prior?.status == OutboxStatus.inFlight) {
            throw const CollectionBeingSent();
          }
          // Only drop an entry that has not already been accepted. If the
          // server has it, deleting the record here would lose the audit trail
          // of what was sent.
          await (delete(outboxEntries)..where(
                (t) =>
                    t.id.equals(priorOutboxId) &
                    t.status.isNotValue(OutboxStatus.synced.name),
              ))
              .go();
        }
        await (delete(
          collectionRecords,
        )..where((t) => t.id.equals(existing.id))).go();
      }

      final now = DateTime.now();
      final outboxId = await into(outboxEntries).insert(
        OutboxEntriesCompanion.insert(
          type: OutboxType.collection,
          payloadJson: jsonEncode(payload.toJson()),
          idempotencyKey: _uuid.v4(),
          createdAt: now,
          workingDate: payload.transactionDate,
        ),
      );

      await into(collectionRecords).insert(
        CollectionRecordsCompanion.insert(
          outboxId: Value(outboxId),
          memberId: payload.memberId,
          groupId: payload.groupId,
          registerId: registerId,
          officeId: payload.officeId,
          workingDate: payload.transactionDate,
          compulsorySaving: Value(payload.compulsorySavingCollectionAmount),
          voluntarySaving: Value(payload.volunteerSavingCollectionAmount),
          // Rebate folds into the loan figure so the stored parts still add
          // up to totalAmount; the per-loan split lives in the payload.
          loanAmount: Value(payload.loanTotal + payload.rebateTotal),
          termSavingAmount: Value(payload.termTotal),
          compulsorySavingRefund: Value(payload.compulsorySavingRefund),
          voluntarySavingRefund: Value(payload.volunteerSavingRefund),
          totalAmount: payload.total,
          createdAt: now,
        ),
      );

      return outboxId;
    });
  }

  /// Collections recorded for a group on a date, keyed by member.
  Stream<Map<int, CollectionRow>> watchGroupCollections({
    required int groupId,
    required DateTime workingDate,
  }) {
    return (select(collectionRecords)..where(
          (t) => t.groupId.equals(groupId) & t.workingDate.equals(workingDate),
        ))
        .watch()
        .map((rows) => {for (final row in rows) row.memberId: row});
  }

  /// Today's collections for a group with their upload state, keyed by member.
  ///
  /// The daily-sheet record alone cannot say whether the money reached the
  /// server — that lives on its outbox entry — so the two are joined. Watched
  /// on both tables: the row changes from queued to uploaded the moment the
  /// push marks the entry synced, without the sheet being reopened.
  Stream<Map<int, MemberCollectionStatus>> watchGroupCollectionStatus({
    required int groupId,
    required DateTime workingDate,
  }) {
    final query =
        select(collectionRecords).join([
          leftOuterJoin(
            outboxEntries,
            outboxEntries.id.equalsExp(collectionRecords.outboxId),
          ),
        ])..where(
          collectionRecords.groupId.equals(groupId) &
              collectionRecords.workingDate.equals(workingDate),
        );

    return query.watch().map(
      (rows) => {
        for (final row in rows)
          row.readTable(collectionRecords).memberId: MemberCollectionStatus(
            record: row.readTable(collectionRecords),
            outbox: row.readTableOrNull(outboxEntries),
          ),
      },
    );
  }

  Future<CollectionRow?> collectionFor({
    required int memberId,
    required DateTime workingDate,
  }) =>
      (select(collectionRecords)..where(
            (t) =>
                t.memberId.equals(memberId) & t.workingDate.equals(workingDate),
          ))
          .getSingleOrNull();

  /// Everything collected on one date, across every group and register.
  ///
  /// Drives the dashboard's "today" figures. Watched rather than fetched so the
  /// home tab updates the moment a collection is saved in the collection tab —
  /// with an IndexedStack shell both are alive at once.
  Stream<List<CollectionRow>> watchCollectionsOn(DateTime workingDate) =>
      (select(
        collectionRecords,
      )..where((t) => t.workingDate.equals(workingDate))).watch();

  // --- Editing the queue (Sync screen) ----------------------------------

  /// Replaces a queued collection with the officer's corrected figures.
  ///
  /// Updates both rows **in place**: the outbox entry keeps its id, idempotency
  /// key, creation time and working date, so it keeps its place in the FIFO
  /// queue; a `failed` entry goes back to `pending` with its error cleared.
  /// The status is re-read inside the transaction, so an entry the push picked
  /// up meanwhile is refused rather than changed under it.
  Future<EditOutcome> replaceQueuedCollection({
    required int outboxId,
    required CollectionPayload payload,
  }) {
    return transaction(() async {
      final row = await (select(
        outboxEntries,
      )..where((t) => t.id.equals(outboxId))).getSingleOrNull();
      final blocked = editBlockedBy(row);
      if (blocked != null) return blocked;

      await (update(outboxEntries)..where((t) => t.id.equals(outboxId))).write(
        OutboxEntriesCompanion(
          payloadJson: Value(jsonEncode(payload.toJson())),
          status: const Value(OutboxStatus.pending),
          lastError: const Value(null),
        ),
      );
      await (update(
        collectionRecords,
      )..where((t) => t.outboxId.equals(outboxId))).write(
        CollectionRecordsCompanion(
          compulsorySaving: Value(payload.compulsorySavingCollectionAmount),
          voluntarySaving: Value(payload.volunteerSavingCollectionAmount),
          loanAmount: Value(payload.loanTotal + payload.rebateTotal),
          termSavingAmount: Value(payload.termTotal),
          compulsorySavingRefund: Value(payload.compulsorySavingRefund),
          voluntarySavingRefund: Value(payload.volunteerSavingRefund),
          totalAmount: Value(payload.total),
        ),
      );
      return EditOutcome.done;
    });
  }

  /// Removes a queued collection and its daily-sheet record, so the member
  /// shows as not collected again. Refused for an entry sending or uploaded.
  Future<EditOutcome> deleteQueuedCollection(int outboxId) {
    return transaction(() async {
      final row = await (select(
        outboxEntries,
      )..where((t) => t.id.equals(outboxId))).getSingleOrNull();
      final blocked = editBlockedBy(row);
      if (blocked != null) return blocked;

      await (delete(
        collectionRecords,
      )..where((t) => t.outboxId.equals(outboxId))).go();
      await (delete(outboxEntries)..where((t) => t.id.equals(outboxId))).go();
      return EditOutcome.done;
    });
  }

  // --- Outbox -------------------------------------------------------------

  /// Collections ready to send, oldest first.
  ///
  /// Ordered by creation so a member's collections reach the server in the
  /// order they happened.
  ///
  /// Restricted to [OutboxType.collection] on purpose: member registrations and
  /// loan proposals share this queue but have no endpoint whatsoever, so
  /// attempting to send them would produce a stream of failures against a route
  /// that was never published. They stay queued and are reported separately.
  ///
  /// Ordered by `id` after `createdAt`: drift stores a `DateTime` as **whole
  /// seconds**, so two collections saved in the same second are tied on
  /// timestamp alone and would come back in arbitrary order. An officer can
  /// easily record two members inside one second, and the autoincrement id is
  /// the only true record of insertion order.
  Future<List<OutboxRow>> pendingEntries({int limit = 50}) =>
      (select(outboxEntries)
            ..where(
              (t) =>
                  t.status.equalsValue(OutboxStatus.pending) &
                  t.type.equalsValue(OutboxType.collection),
            )
            ..orderBy([
              (t) => OrderingTerm(expression: t.createdAt),
              (t) => OrderingTerm(expression: t.id),
            ])
            ..limit(limit))
          .get();

  /// Queued member registrations waiting to be approved to the server.
  ///
  /// Includes both `pending` and `failed` entries so an officer can retry
  /// entries rejected earlier.
  Future<List<OutboxRow>> pendingMemberEntries({int limit = 50}) =>
      (select(outboxEntries)
            ..where(
              (t) =>
                  (t.status.equalsValue(OutboxStatus.pending) |
                      t.status.equalsValue(OutboxStatus.failed)) &
                  t.type.equalsValue(OutboxType.memberEntry),
            )
            ..orderBy([
              (t) => OrderingTerm(expression: t.createdAt),
              (t) => OrderingTerm(expression: t.id),
            ])
            ..limit(limit))
          .get();

  /// Fetches a single outbox entry by id.
  Future<OutboxRow?> getOutboxEntry(int id) =>
      (select(outboxEntries)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Updates an outbox entry's payloadJson and optionally workingDate.
  Future<void> updateOutboxPayload(
    int id, {
    required String payloadJson,
    DateTime? workingDate,
  }) async {
    await (update(outboxEntries)..where((t) => t.id.equals(id))).write(
      OutboxEntriesCompanion(
        payloadJson: Value(payloadJson),
        workingDate:
            workingDate != null ? Value(workingDate) : const Value.absent(),
      ),
    );
  }

  /// How much unsent work is on the device, for the sign-out warning.
  ///
  /// Signing out wipes local data, so an officer needs to know what they are
  /// about to destroy — a count alone does not convey it; the amount does.
  Future<({int count, double amount})> pendingSummary() async {
    final rows = await (select(
      outboxEntries,
    )..where((t) => t.status.isNotValue(OutboxStatus.synced.name))).get();
    if (rows.isEmpty) return (count: 0, amount: 0.0);

    final ids = rows.map((r) => r.id).toList();
    final records = await (select(
      collectionRecords,
    )..where((t) => t.outboxId.isIn(ids))).get();

    return (
      count: rows.length,
      amount: records.fold<double>(0, (sum, r) => sum + r.totalAmount),
    );
  }

  Stream<int> watchPendingCount() {
    final count = outboxEntries.id.count();
    final query = selectOnly(outboxEntries)
      ..addColumns([count])
      ..where(outboxEntries.status.isNotValue(OutboxStatus.synced.name));
    return query.map((row) => row.read(count) ?? 0).watchSingle();
  }

  /// Unsent collections and member registrations.
  ///
  /// Loan proposals are excluded deliberately: they have no endpoint, so they
  /// can never clear and must not block anything. This is the work that has to
  /// reach the server before a register's snapshot can be swapped out for
  /// another — deleting the register's members would strand it.
  Future<int> pendingUploadCount() {
    final count = outboxEntries.id.count();
    final query = selectOnly(outboxEntries)
      ..addColumns([count])
      ..where(
        outboxEntries.status.isNotValue(OutboxStatus.synced.name) &
            (outboxEntries.type.equalsValue(OutboxType.collection) |
                outboxEntries.type.equalsValue(OutboxType.memberEntry)),
      );
    return query.map((row) => row.read(count) ?? 0).getSingle();
  }

  Stream<List<OutboxRow>> watchOutbox() =>
      (select(outboxEntries)..orderBy([
            (t) =>
                OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
            (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
          ]))
          .watch();

  /// The queue with the context an officer actually needs to read it.
  ///
  /// A raw outbox row carries a type, a date and a blob of JSON — which tells
  /// nobody anything. What matters when work has not uploaded is *whose* money
  /// it is and *how much*, so the entry is joined back to its collection record,
  /// member and group.
  ///
  /// Left joins throughout: member entries and loan proposals have no
  /// collection record, and a collection whose member was later removed from
  /// the register upstream must still appear here rather than vanishing from
  /// the queue.
  Stream<List<OutboxEntryView>> watchOutboxDetailed() {
    final query =
        select(outboxEntries).join([
          leftOuterJoin(
            collectionRecords,
            collectionRecords.outboxId.equalsExp(outboxEntries.id),
          ),
          leftOuterJoin(
            members,
            members.id.equalsExp(collectionRecords.memberId),
          ),
          leftOuterJoin(groups, groups.id.equalsExp(collectionRecords.groupId)),
        ])..orderBy([
          OrderingTerm(
            expression: outboxEntries.createdAt,
            mode: OrderingMode.desc,
          ),
          // Second-resolution timestamps tie easily; the id breaks it.
          OrderingTerm(expression: outboxEntries.id, mode: OrderingMode.desc),
        ]);

    return query.watch().map(
      (rows) => [
        for (final row in rows)
          OutboxEntryView(
            entry: row.readTable(outboxEntries),
            record: row.readTableOrNull(collectionRecords),
            member: row.readTableOrNull(members),
            group: row.readTableOrNull(groups),
          ),
      ],
    );
  }

  Future<void> markInFlight(List<int> ids) =>
      (update(outboxEntries)..where((t) => t.id.isIn(ids))).write(
        const OutboxEntriesCompanion(status: Value(OutboxStatus.inFlight)),
      );

  Future<void> markSynced(List<String> idempotencyKeys) =>
      (update(
        outboxEntries,
      )..where((t) => t.idempotencyKey.isIn(idempotencyKeys))).write(
        const OutboxEntriesCompanion(status: Value(OutboxStatus.synced)),
      );

  /// Returns an entry to the queue after a retryable failure.
  Future<void> markRetryable(List<int> ids, String error) async {
    for (final id in ids) {
      final row = await (select(
        outboxEntries,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      if (row == null) continue;
      await (update(outboxEntries)..where((t) => t.id.equals(id))).write(
        OutboxEntriesCompanion(
          status: const Value(OutboxStatus.pending),
          attempts: Value(row.attempts + 1),
          lastError: Value(error),
        ),
      );
    }
  }

  Future<void> markFailed(List<int> ids, String error) async {
    for (final id in ids) {
      final row = await (select(
        outboxEntries,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      if (row == null) continue;
      await (update(outboxEntries)..where((t) => t.id.equals(id))).write(
        OutboxEntriesCompanion(
          status: const Value(OutboxStatus.failed),
          attempts: Value(row.attempts + 1),
          lastError: Value(error),
        ),
      );
    }
  }

  /// Recovers entries left mid-flight by a crash or a kill.
  ///
  /// An `inFlight` entry may or may not have reached the server, so it is
  /// returned to the queue rather than assumed either way. Its idempotency key
  /// is unchanged, which is what makes the retry safe — provided the server
  /// honours it (see the outstanding request to the vendor).
  Future<int> recoverInterrupted() =>
      (update(
        outboxEntries,
      )..where((t) => t.status.equalsValue(OutboxStatus.inFlight))).write(
        const OutboxEntriesCompanion(status: Value(OutboxStatus.pending)),
      );
}

/// An outbox entry with the member and group it belongs to.
class OutboxEntryView {
  OutboxEntryView({
    required this.entry,
    this.record,
    this.member,
    this.group,
  });

  final OutboxRow entry;
  final CollectionRow? record;
  final MemberRow? member;
  final GroupRow? group;

  Map<String, dynamic>? _cachedPayload;

  bool get isCollection => entry.type == OutboxType.collection;
  bool get isSynced => entry.status == OutboxStatus.synced;
  bool get hasFailed => entry.status == OutboxStatus.failed;
  bool get isWaiting =>
      entry.status == OutboxStatus.pending ||
      entry.status == OutboxStatus.inFlight;

  /// Whether the officer may still change or remove it: only work the server
  /// has not taken (waiting, not yet sending; or failed).
  bool get isEditable => editBlockedBy(entry) == null;

  /// Whose entry this is.
  ///
  /// Falls back to the payload for member entries and loan proposals, which
  /// have no member row yet — the whole point of those is that the member does
  /// not exist on the server.
  String get title {
    final name = member?.name.trim();
    if (name != null && name.isNotEmpty) return name;

    final fromPayload = _payload['memberName'];
    if (fromPayload is String && fromPayload.trim().isNotEmpty) {
      return fromPayload.trim();
    }
    return switch (entry.type) {
      OutboxType.collection => 'Collection',
      OutboxType.memberEntry => 'New member',
      OutboxType.loanProposal => 'Loan proposal',
    };
  }

  /// The money at stake, where there is any.
  double? get amount {
    if (record != null) return record!.totalAmount;
    final proposed = _payload['proposedAmount'];
    if (proposed is num) return proposed.toDouble();
    return null;
  }

  /// The group this entry belongs to, so the queue can be read group by group.
  ///
  /// A collection carries a joined group row. A queued new member has no row
  /// yet — the member is not on the server — so its group name comes from the
  /// payload the form built. Empty when neither is known (a collection whose
  /// member was removed upstream).
  String get groupName {
    final fromRow = group?.name.trim();
    if (fromRow != null && fromRow.isNotEmpty) return fromRow;

    final fromPayload = _payload['groupName'];
    if (fromPayload is String && fromPayload.trim().isNotEmpty) {
      return fromPayload.trim();
    }
    return '';
  }

  Map<String, dynamic> get _payload {
    if (_cachedPayload != null) return _cachedPayload!;
    try {
      final decoded = jsonDecode(entry.payloadJson);
      return _cachedPayload =
          decoded is Map<String, dynamic> ? decoded : const {};
    } catch (_) {
      return _cachedPayload = const {};
    }
  }
}
