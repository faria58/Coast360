import 'dart:convert';

import 'package:coast_mfi/core/database/app_database.dart';
import 'package:coast_mfi/core/database/daos/collection_dao.dart';
import 'package:coast_mfi/core/database/daos/submission_dao.dart';
import 'package:coast_mfi/core/database/tables/outbox_tables.dart';
import 'package:coast_mfi/features/collection/data/mock_upload_port.dart';
import 'package:coast_mfi/features/collection/domain/entities/collection_payload.dart';
import 'package:coast_mfi/features/collection/domain/usecases/push_outbox_usecase.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Member entries and loan proposals share the outbox with collections, but
/// have no endpoint whatsoever — not even a documented one that 404s.
void main() {
  late AppDatabase db;
  late SubmissionDao submissions;
  late CollectionDao collections;
  late MockUploadPort port;
  late PushOutboxUsecase push;

  final workingDate = DateTime(2026, 8, 3);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    submissions = SubmissionDao(db);
    collections = CollectionDao(db);
    port = MockUploadPort();
    push = PushOutboxUsecase(collections, port);
  });

  tearDown(() => db.close());

  test('a member entry is queued with its payload intact', () async {
    await submissions.enqueue(
      type: OutboxType.memberEntry,
      workingDate: workingDate,
      payload: {'memberName': 'Rina Akter', 'groupId': 24, 'nid': '1989221943'},
    );

    final row = (await db.select(db.outboxEntries).get()).single;
    expect(row.type, OutboxType.memberEntry);
    expect(row.status, OutboxStatus.pending);

    final payload = jsonDecode(row.payloadJson) as Map<String, dynamic>;
    expect(payload['memberName'], 'Rina Akter');
    expect(payload['nid'], '1989221943');
  });

  test('a loan proposal is queued', () async {
    await submissions.enqueue(
      type: OutboxType.loanProposal,
      workingDate: workingDate,
      payload: {'memberId': 514, 'componentId': 1, 'proposedAmount': 50000},
    );

    expect(await submissions.countByType(OutboxType.loanProposal), 1);
  });

  test('the push engine leaves them alone', () async {
    // Attempting to send these would produce a stream of failures against a
    // route that was never published, and would bury the collection entries
    // that *do* have a documented path.
    await submissions.enqueue(
      type: OutboxType.memberEntry,
      workingDate: workingDate,
      payload: const {'memberName': 'Rina Akter'},
    );
    await submissions.enqueue(
      type: OutboxType.loanProposal,
      workingDate: workingDate,
      payload: const {'memberId': 514},
    );
    await collections.saveCollection(
      payload: CollectionPayload(
        officeId: 93,
        groupId: 24,
        memberId: 514,
        transactionDate: workingDate,
        compulsorySavingCollectionAmount: 500,
      ),
      registerId: 1,
    );

    final result = await push();

    // Only the collection goes.
    expect(result.sent, 1);
    expect(port.received, hasLength(1));
    expect(port.received.single.payload.memberId, 514);

    // The other two are untouched and still safe.
    final untouched = (await db.select(db.outboxEntries).get()).where(
      (e) => e.type != OutboxType.collection,
    );
    expect(untouched, hasLength(2));
    expect(untouched.every((e) => e.status == OutboxStatus.pending), isTrue);
    expect(untouched.every((e) => e.attempts == 0), isTrue);
  });

  test('each submission gets a unique idempotency key', () async {
    for (var i = 0; i < 3; i++) {
      await submissions.enqueue(
        type: OutboxType.memberEntry,
        workingDate: workingDate,
        payload: {'memberName': 'Member $i'},
      );
    }

    final keys = (await db.select(db.outboxEntries).get())
        .map((e) => e.idempotencyKey)
        .toSet();
    expect(keys, hasLength(3));
  });

  test('collections may not be enqueued through this path', () {
    // They must go through CollectionDao, which also writes the daily-sheet
    // record in the same transaction.
    expect(
      () => submissions.enqueue(
        type: OutboxType.collection,
        workingDate: workingDate,
        payload: const {},
      ),
      throwsA(isA<AssertionError>()),
    );
  });
}
