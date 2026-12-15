import 'dart:convert';
import 'dart:io';

import 'package:coast_mfi/core/database/app_database.dart';
import 'package:coast_mfi/core/database/daos/collection_dao.dart';
import 'package:coast_mfi/core/database/daos/sync_dao.dart';
import 'package:coast_mfi/core/database/tables/outbox_tables.dart';
import 'package:coast_mfi/core/network/api_envelope.dart';
import 'package:coast_mfi/features/collection/domain/entities/collection_payload.dart';
import 'package:coast_mfi/features/sync/data/models/export_models.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// A register sync replaces the server's snapshot wholesale — delete then
/// insert — rather than merging into it. That is deliberate: a member removed
/// from a register upstream must disappear locally too, or an officer would go
/// on collecting from someone no longer on the register.
///
/// The safety condition for that design is that a re-sync must never touch the
/// officer's own work. These tests hold it to that: collections recorded and
/// queued before a sync survive it untouched, including the amounts, which are
/// serialised at save time and must not drift when the server's dues change.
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
  });

  tearDown(() => db.close());

  Future<void> recordCollection({double amount = 500}) =>
      collectionDao.saveCollection(
        payload: CollectionPayload(
          officeId: 93,
          groupId: 24,
          memberId: 514,
          transactionDate: workingDate,
          compulsorySavingCollectionAmount: amount,
        ),
        registerId: 1,
      );

  test('a re-sync leaves recorded collections untouched', () async {
    await recordCollection();
    await syncDao.replaceRegisterData(registerId: 1, export: export);

    final records = await db.select(db.collectionRecords).get();
    expect(records, hasLength(1));
    expect(records.single.totalAmount, 500);
  });

  test('a re-sync leaves the upload queue untouched', () async {
    await recordCollection();
    final before = (await db.select(db.outboxEntries).get()).single;

    await syncDao.replaceRegisterData(registerId: 1, export: export);

    final after = (await db.select(db.outboxEntries).get()).single;
    expect(after.id, before.id);
    expect(after.status, OutboxStatus.pending);
    // The key must survive, or a retry after the sync could double-post.
    expect(after.idempotencyKey, before.idempotencyKey);
    expect(after.payloadJson, before.payloadJson);
  });

  test(
    'a changed due on the server does not alter a queued collection',
    () async {
      await recordCollection(amount: 500);

      // The server now reports a different due for this member's loan.
      final updated = export.copyWith(
        members: [
          for (final member in export.members!)
            if (member.memberId == 514)
              member.copyWith(
                generalSaving: const GeneralSavingModel(
                  compulsorySummaryId: 343,
                  compulsoryAmount: 999,
                ),
              )
            else
              member,
        ],
      );
      await syncDao.replaceRegisterData(registerId: 1, export: updated);

      // The recorded amount is what the officer actually took, and the payload
      // was serialised then. Neither may follow the server's new figure.
      final record = (await db.select(db.collectionRecords).get()).single;
      expect(record.totalAmount, 500);

      final queued = (await db.select(db.outboxEntries).get()).single;
      final payload = jsonDecode(queued.payloadJson) as Map<String, dynamic>;
      expect(payload['compulsorySavingCollectionAmount'], 500);

      // ...while the member's own due does reflect the new snapshot.
      final member = await (db.select(
        db.members,
      )..where((t) => t.id.equals(514))).getSingle();
      expect(member.compulsoryAmount, 999);
    },
  );

  test('a member removed upstream disappears locally', () async {
    // The reason replace is used rather than merge: a stale member would keep
    // appearing on the daily sheet and could still be collected from.
    final withoutMember = export.copyWith(
      members: export.members!.where((m) => m.memberId != 514).toList(),
    );
    await syncDao.replaceRegisterData(registerId: 1, export: withoutMember);

    final found = await (db.select(
      db.members,
    )..where((t) => t.id.equals(514))).getSingleOrNull();
    expect(found, isNull);
    expect(await db.select(db.members).get(), hasLength(417));
  });

  test(
    'a collection already recorded still uploads after its member is gone',
    () async {
      await recordCollection();

      final withoutMember = export.copyWith(
        members: export.members!.where((m) => m.memberId != 514).toList(),
      );
      await syncDao.replaceRegisterData(registerId: 1, export: withoutMember);

      // The cash was taken; it must still reach the server regardless of what
      // the register looks like now.
      expect(await collectionDao.pendingEntries(), hasLength(1));
    },
  );
}
