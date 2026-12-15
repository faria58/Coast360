import 'package:coast_mfi/core/database/app_database.dart';
import 'package:coast_mfi/core/database/daos/collection_dao.dart';
import 'package:coast_mfi/core/database/tables/outbox_tables.dart';
import 'package:coast_mfi/core/resources/failure.dart';
import 'package:coast_mfi/features/collection/data/mock_upload_port.dart';
import 'package:coast_mfi/features/collection/domain/entities/collection_payload.dart';
import 'package:coast_mfi/features/collection/domain/usecases/push_outbox_usecase.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Milestone 2's acceptance criterion is that work recorded offline "syncs
/// automatically when reconnected". Since every real upload route returns 404,
/// this exercises that whole path against the mock adapter.
void main() {
  late AppDatabase db;
  late CollectionDao dao;
  late MockUploadPort port;
  late PushOutboxUsecase push;

  final workingDate = DateTime(2026, 8, 3);

  CollectionPayload payloadFor(int memberId, {double amount = 500}) =>
      CollectionPayload(
        officeId: 93,
        groupId: 24,
        memberId: memberId,
        transactionDate: workingDate,
        compulsorySavingSummaryId: 343,
        compulsorySavingCollectionAmount: amount,
      );

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = CollectionDao(db);
    port = MockUploadPort();
    push = PushOutboxUsecase(dao, port);
  });

  tearDown(() => db.close());

  group('saving offline', () {
    test('writes the record and the queue entry together', () async {
      await dao.saveCollection(payload: payloadFor(514), registerId: 1);

      final records = await db.select(db.collectionRecords).get();
      final outbox = await db.select(db.outboxEntries).get();

      // Neither may exist without the other: cash recorded but not queued
      // would never reach the server, and queued but not recorded would vanish
      // from the officer's daily sheet.
      expect(records, hasLength(1));
      expect(outbox, hasLength(1));
      expect(records.single.outboxId, outbox.single.id);
      expect(outbox.single.status, OutboxStatus.pending);
    });

    test('stamps the working date, not the device clock', () async {
      await dao.saveCollection(payload: payloadFor(514), registerId: 1);

      final record = (await db.select(db.collectionRecords).get()).single;
      expect(record.workingDate, workingDate);
      expect(record.totalAmount, 500);
    });

    test('re-saving a member on the same date replaces the entry', () async {
      await dao.saveCollection(
        payload: payloadFor(514, amount: 500),
        registerId: 1,
      );
      await dao.saveCollection(
        payload: payloadFor(514, amount: 750),
        registerId: 1,
      );

      // A corrected amount is an edit of today's visit, not a second visit —
      // and crucially the superseded figure must not still be in flight.
      final records = await db.select(db.collectionRecords).get();
      final pending = await dao.pendingEntries();
      expect(records, hasLength(1));
      expect(records.single.totalAmount, 750);
      expect(pending, hasLength(1));
    });

    test(
      'the same member on a different date is a separate collection',
      () async {
        await dao.saveCollection(payload: payloadFor(514), registerId: 1);
        await dao.saveCollection(
          payload: CollectionPayload(
            officeId: 93,
            groupId: 24,
            memberId: 514,
            transactionDate: DateTime(2026, 8, 4),
            compulsorySavingCollectionAmount: 200,
          ),
          registerId: 1,
        );

        expect(await db.select(db.collectionRecords).get(), hasLength(2));
      },
    );
  });

  group('the full loop', () {
    test('offline entries drain and are marked synced', () async {
      for (final memberId in [514, 515, 516]) {
        await dao.saveCollection(payload: payloadFor(memberId), registerId: 1);
      }
      expect(await dao.pendingEntries(), hasLength(3));

      final result = await push();

      expect(result.sent, 3);
      expect(result.remaining, 0);
      expect(port.received, hasLength(3));

      final statuses = (await db.select(db.outboxEntries).get())
          .map((e) => e.status)
          .toSet();
      expect(statuses, {OutboxStatus.synced});
    });

    test('each entry carries a distinct idempotency key', () async {
      for (final memberId in [514, 515, 516]) {
        await dao.saveCollection(payload: payloadFor(memberId), registerId: 1);
      }
      await push();

      final keys = port.received.map((i) => i.idempotencyKey).toList();
      expect(keys.toSet(), hasLength(3));
    });

    test('the payload carries an ISO 8601 date and sourceBy M', () async {
      await dao.saveCollection(payload: payloadFor(514), registerId: 1);
      await push();

      final json = port.received.single.payload.toJson();
      expect(json['transactionDate'], '2026-08-03T00:00:00');
      expect(json['sourceBy'], 'M');
      expect(json['officeId'], 93);
    });
  });

  group('when upload fails', () {
    test('an offline failure keeps work queued, never consumed', () async {
      await dao.saveCollection(payload: payloadFor(514), registerId: 1);
      port.failWith = Failure(message: 'no network', kind: FailureKind.offline);

      final result = await push();

      expect(result.sent, 0);
      expect(result.remaining, 1);
      final entry = (await db.select(db.outboxEntries).get()).single;
      expect(entry.status, OutboxStatus.pending);
      expect(entry.attempts, 1);
    });

    test('a missing route keeps work queued and is reported as such', () async {
      // This is today's real state for every /collection/* path.
      await dao.saveCollection(payload: payloadFor(514), registerId: 1);
      port.failWith = Failure(
        message: 'not available yet',
        kind: FailureKind.routeMissing,
      );

      final result = await push();

      expect(result.isBlockedByMissingRoute, isTrue);
      expect(
        (await db.select(db.outboxEntries).get()).single.status,
        OutboxStatus.pending,
      );
    });

    test('a definite server rejection parks the entry as failed', () async {
      await dao.saveCollection(payload: payloadFor(514), registerId: 1);
      port.failWith = Failure(message: 'rejected', kind: FailureKind.server);

      await push();

      final entry = (await db.select(db.outboxEntries).get()).single;
      expect(entry.status, OutboxStatus.failed);
      expect(entry.lastError, 'rejected');
    });

    test('queued work survives and uploads once the server recovers', () async {
      await dao.saveCollection(payload: payloadFor(514), registerId: 1);
      port.failWith = Failure(message: 'offline', kind: FailureKind.offline);
      await push();

      port.failWith = null;
      final result = await push();

      expect(result.sent, 1);
      expect(result.remaining, 0);
    });
  });

  group('crash recovery', () {
    test(
      'an entry left in flight is retried, not lost or assumed sent',
      () async {
        await dao.saveCollection(payload: payloadFor(514), registerId: 1);
        final id = (await db.select(db.outboxEntries).get()).single.id;

        // Simulate a kill mid-upload: the entry may or may not have reached the
        // server, and assuming either way is wrong.
        await dao.markInFlight([id]);

        final result = await push();

        expect(result.sent, 1);
        expect(port.received, hasLength(1));
      },
    );

    test('a retry reuses the original idempotency key', () async {
      await dao.saveCollection(payload: payloadFor(514), registerId: 1);
      final original =
          (await db.select(db.outboxEntries).get()).single.idempotencyKey;

      port.failWith = Failure(message: 'offline', kind: FailureKind.offline);
      await push();
      port.failWith = null;
      await push();

      // Without a stable key, a timeout after the server committed would post
      // the same cash collection twice.
      expect(port.received.single.idempotencyKey, original);
    });
  });

  test(
    'entries queue in the order they were recorded, within one second',
    () async {
      // Drift stores a DateTime as whole seconds, so several collections saved in
      // the same second tie on timestamp and would otherwise drain in arbitrary
      // order. An officer works down a group quickly enough for that to happen,
      // and the queue is meant to reach the server in the order the money did.
      for (final memberId in [514, 515, 516, 517, 518]) {
        await dao.saveCollection(payload: payloadFor(memberId), registerId: 1);
      }

      final pending = await dao.pendingEntries();
      expect(
        pending.map((e) => e.id).toList(),
        List.of(pending.map((e) => e.id))..sort(),
      );

      await push();
      expect(port.received.map((i) => i.payload.memberId).toList(), [
        514,
        515,
        516,
        517,
        518,
      ]);
    },
  );

  test('pending count excludes synced entries', () async {
    await dao.saveCollection(payload: payloadFor(514), registerId: 1);
    await dao.saveCollection(payload: payloadFor(515), registerId: 1);
    expect(await dao.watchPendingCount().first, 2);

    await push();
    expect(await dao.watchPendingCount().first, 0);
  });

  test('[TASK-002] T16 a queued DPS line reaches the upload', () async {
    // The push's own decoder used to drop `dps` and `fdr`, so a DPS
    // collection was uploaded with `dps: []` (TASK-001 report, SP-1).
    await dao.saveCollection(
      payload: CollectionPayload(
        officeId: 93,
        groupId: 24,
        memberId: 514,
        transactionDate: workingDate,
        dps: const [
          TermCollection(
            summaryId: 901,
            collectionAmount: 200,
            kind: TermKind.dps,
          ),
        ],
      ),
      registerId: 1,
    );

    await push();

    final sent = port.received.single.payload.toJson();
    expect(sent['dps'], [
      {'dpsSummaryId': 901, 'dpsCollectionAmount': 200.0, 'dpsRefund': 0.0},
    ]);
  });

  test('amounts go on the wire as whole-taka integers', () {
    // 06 Oct 2026: the server bound `1000.0` as Int32 and refused it (400).
    final json = CollectionPayload(
      officeId: 93,
      groupId: 12,
      memberId: 254,
      transactionDate: workingDate,
      compulsorySavingCollectionAmount: 1000,
      compulsorySavingRefund: 200,
      loans: const [
        LoanCollection(
          loanSummaryId: 13,
          collectionAmount: 500,
          rebateAmount: 0,
        ),
      ],
      dps: const [
        TermCollection(
          summaryId: 901,
          collectionAmount: 250,
          kind: TermKind.dps,
        ),
      ],
    ).toJson();

    expect(json['compulsorySavingCollectionAmount'], isA<int>());
    expect(json['compulsorySavingRefund'], 200);
    final loan = (json['loans'] as List).single as Map;
    expect(loan['loanCollectionAmount'], isA<int>());
    final dps = (json['dps'] as List).single as Map;
    expect(dps['dpsCollectionAmount'], 250);
    expect(dps['dpsCollectionAmount'], isA<int>());
  });
}
