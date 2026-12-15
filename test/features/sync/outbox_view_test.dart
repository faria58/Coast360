import 'dart:convert';
import 'dart:io';

import 'package:coast_mfi/core/database/app_database.dart';
import 'package:coast_mfi/core/database/daos/collection_dao.dart';
import 'package:coast_mfi/core/database/daos/submission_dao.dart';
import 'package:coast_mfi/core/database/daos/sync_dao.dart';
import 'package:coast_mfi/core/database/tables/outbox_tables.dart';
import 'package:coast_mfi/core/network/api_envelope.dart';
import 'package:coast_mfi/features/collection/domain/entities/collection_payload.dart';
import 'package:coast_mfi/features/sync/data/models/export_models.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// The upload queue has to be readable by a field officer, not just by a
/// developer. These cover the join that turns a raw outbox row — a type, a date
/// and a blob of JSON — into "Rina Akter, ৳500.00".
void main() {
  late AppDatabase db;
  late SyncDao syncDao;
  late CollectionDao collectionDao;
  late SubmissionDao submissionDao;
  late ExportModel export;

  final workingDate = DateTime(2026, 8, 3);

  setUpAll(() {
    final json =
        jsonDecode(
              File('test/fixtures/export_register_1.json').readAsStringSync(),
            )
            as Map<String, dynamic>;
    export = ApiEnvelope.fromJson<ExportModel>(
      json,
      (data) => ExportModel.fromJson(data as Map<String, dynamic>),
    ).data!;
  });

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    syncDao = SyncDao(db);
    collectionDao = CollectionDao(db);
    submissionDao = SubmissionDao(db);

    await syncDao.upsertRegisters([
      const RegisterModel(registerId: 1, registerName: 'Reg-01'),
    ]);
    await syncDao.replaceRegisterData(registerId: 1, export: export);
  });

  tearDown(() => db.close());

  Future<void> recordFor(int memberId, {double amount = 500}) =>
      collectionDao.saveCollection(
        payload: CollectionPayload(
          officeId: 93,
          groupId: 24,
          memberId: memberId,
          transactionDate: workingDate,
          compulsorySavingSummaryId: 343,
          compulsorySavingCollectionAmount: amount,
        ),
        registerId: 1,
      );

  test('names the member and the amount', () async {
    await recordFor(514, amount: 725.50);

    final view = (await collectionDao.watchOutboxDetailed().first).single;

    // The whole point: an officer asked "what has not uploaded?" can answer.
    expect(view.title, 'Rina Akter');
    expect(view.member?.code, '03120');
    expect(view.amount, 725.50);
    expect(view.isCollection, isTrue);
    expect(view.isWaiting, isTrue);
  });

  test('carries the group the member belongs to', () async {
    await recordFor(514);
    final view = (await collectionDao.watchOutboxDetailed().first).single;
    expect(view.group, isNotNull);
    expect(view.group!.id, 24);
  });

  test('names the group a collection belongs to', () async {
    await recordFor(514);
    final view = (await collectionDao.watchOutboxDetailed().first).single;

    // What the queue groups a registered collection by.
    expect(view.groupName, isNotEmpty);
    expect(view.groupName, view.group!.name);
  });

  test('reads a new member group name from its payload', () async {
    // A queued member has no row yet, so the group comes off the form's payload.
    await submissionDao.enqueue(
      type: OutboxType.memberEntry,
      workingDate: workingDate,
      payload: const {'memberName': 'Salma Begum', 'groupName': 'South Group'},
    );

    final view = (await collectionDao.watchOutboxDetailed().first).single;
    expect(view.groupName, 'South Group');
  });

  test('survives its member being removed from the register upstream', () async {
    await recordFor(514);

    final withoutMember = export.copyWith(
      members: export.members!.where((m) => m.memberId != 514).toList(),
    );
    await syncDao.replaceRegisterData(registerId: 1, export: withoutMember);

    // Left joins throughout: the cash was taken and still has to be visible in
    // the queue, even though the member row is gone.
    final view = (await collectionDao.watchOutboxDetailed().first).single;
    expect(view.member, isNull);
    expect(view.amount, 500);
    expect(view.title, 'Collection');
  });

  test('reads a member entry name out of its payload', () async {
    // No member row exists for these — the member is not on the server yet —
    // so the title has to come from the submitted form.
    await submissionDao.enqueue(
      type: OutboxType.memberEntry,
      workingDate: workingDate,
      payload: const {'memberName': 'Salma Begum', 'groupId': 24},
    );

    final view = (await collectionDao.watchOutboxDetailed().first).single;
    expect(view.title, 'Salma Begum');
    expect(view.isCollection, isFalse);
    expect(view.amount, isNull);
  });

  test('shows a loan proposal amount', () async {
    await submissionDao.enqueue(
      type: OutboxType.loanProposal,
      workingDate: workingDate,
      payload: const {'memberId': 514, 'proposedAmount': 50000},
    );

    final view = (await collectionDao.watchOutboxDetailed().first).single;
    expect(view.amount, 50000);
  });

  test('newest first', () async {
    await recordFor(514);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await recordFor(515);

    final views = await collectionDao.watchOutboxDetailed().first;
    expect(views.first.record!.memberId, 515);
  });

  test('stores the exact payload that would be sent', () async {
    await recordFor(514, amount: 500);

    final view = (await collectionDao.watchOutboxDetailed().first).single;
    final payload = jsonDecode(view.entry.payloadJson) as Map<String, dynamic>;

    // The upload contract is still unverified against a live endpoint, so the
    // wire format is asserted here rather than assumed.
    expect(payload['transactionDate'], '2026-08-03T00:00:00');
    expect(payload['sourceBy'], 'M');
    expect(payload['compulsorySavingCollectionAmount'], 500);
  });

  test('a malformed payload does not break the queue', () async {
    await db
        .into(db.outboxEntries)
        .insert(
          OutboxEntriesCompanion.insert(
            type: OutboxType.memberEntry,
            payloadJson: 'not json at all',
            idempotencyKey: 'broken-1',
            createdAt: DateTime.now(),
            workingDate: workingDate,
          ),
        );

    final view = (await collectionDao.watchOutboxDetailed().first).single;
    expect(view.title, 'New member');
    expect(view.amount, isNull);
  });
}
