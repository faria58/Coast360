import 'dart:convert';
import 'dart:io';

import 'package:coast_mfi/core/database/app_database.dart';
import 'package:coast_mfi/core/database/daos/collection_dao.dart';
import 'package:coast_mfi/core/database/daos/sync_dao.dart';
import 'package:coast_mfi/core/network/api_envelope.dart';
import 'package:coast_mfi/features/collection/domain/entities/collection_payload.dart';
import 'package:coast_mfi/features/sync/data/models/export_models.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Signing out clears the device.
///
/// This reverses an earlier decision to keep the outbox across a logout. The
/// reason for the change is that the synced tables hold a branch's members —
/// names, phone numbers, home addresses, balances — and leaving that on a
/// handset the officer has signed out of is wrong, especially on a device
/// passed between staff.
///
/// The cost is real and is handled in the UI rather than here: unsent
/// collections are an officer's only record of cash in their pocket, so
/// signing out asks first and names the amount about to be destroyed.
void main() {
  late AppDatabase db;
  late SyncDao syncDao;
  late CollectionDao collectionDao;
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

    await syncDao.upsertRegisters([
      const RegisterModel(registerId: 1, registerName: 'Reg-01'),
    ]);
    await syncDao.replaceRegisterData(registerId: 1, export: export);
    await collectionDao.saveCollection(
      payload: CollectionPayload(
        officeId: 93,
        groupId: 24,
        memberId: 514,
        transactionDate: workingDate,
        compulsorySavingCollectionAmount: 500,
      ),
      registerId: 1,
    );
  });

  tearDown(() => db.close());

  test('leaves no member data behind', () async {
    // 418 members with names, phone numbers and addresses — one branch's
    // client list. It must not outlive the session.
    expect(await db.select(db.members).get(), hasLength(418));

    await db.clearAllData();

    expect(await db.select(db.members).get(), isEmpty);
    expect(await db.select(db.groups).get(), isEmpty);
    expect(await db.select(db.memberLoans).get(), isEmpty);
    expect(await db.select(db.memberReports).get(), isEmpty);
  });

  test('clears every table, including reference data and registers', () async {
    await db.clearAllData();

    expect(await db.select(db.registers).get(), isEmpty);
    expect(await db.select(db.loanComponents).get(), isEmpty);
    expect(await db.select(db.loanPurposes).get(), isEmpty);
    expect(await db.select(db.termSavings).get(), isEmpty);
  });

  test('clears recorded collections and the upload queue', () async {
    expect(await db.select(db.collectionRecords).get(), hasLength(1));
    expect(await db.select(db.outboxEntries).get(), hasLength(1));

    await db.clearAllData();

    expect(await db.select(db.collectionRecords).get(), isEmpty);
    expect(await db.select(db.outboxEntries).get(), isEmpty);
  });

  test('reports what is about to be destroyed', () async {
    // What the sign-out dialog reads. A count alone does not convey the cost;
    // the amount is what makes an officer stop and upload first.
    final pending = await collectionDao.pendingSummary();
    expect(pending.count, 1);
    expect(pending.amount, 500);
  });

  test('reports nothing at risk once everything has uploaded', () async {
    final entry = (await db.select(db.outboxEntries).get()).single;
    await collectionDao.markSynced([entry.idempotencyKey]);

    final pending = await collectionDao.pendingSummary();
    expect(pending.count, 0);
    expect(pending.amount, 0);
  });

  test('the database is usable again immediately afterwards', () async {
    // Signing straight back in must not need an app restart.
    await db.clearAllData();

    await syncDao.upsertRegisters([
      const RegisterModel(registerId: 1, registerName: 'Reg-01'),
    ]);
    await syncDao.replaceRegisterData(registerId: 1, export: export);

    expect(await db.select(db.members).get(), hasLength(418));
  });
}
