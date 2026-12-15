import 'dart:convert';
import 'dart:io';

import 'package:coast_mfi/core/database/app_database.dart';
import 'package:coast_mfi/core/database/daos/collection_dao.dart';
import 'package:coast_mfi/core/database/daos/sync_dao.dart';
import 'package:coast_mfi/core/database/tables/outbox_tables.dart';
import 'package:coast_mfi/core/network/api_envelope.dart';
import 'package:coast_mfi/core/services/working_date_service.dart';
import 'package:coast_mfi/features/collection/domain/entities/collection_payload.dart';
import 'package:coast_mfi/features/collection/presentation/cubit/collection_sheet_cubit.dart';
import 'package:coast_mfi/features/sync/data/models/export_models.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The member list must follow a re-download.
///
/// The Collection tab stays alive while the officer syncs on the Sync tab, so
/// a group's sheet that read its members and loans once would keep showing
/// the old dues after the server sent new ones.
void main() {
  late AppDatabase db;
  late SyncDao sync;
  late CollectionDao collections;
  late WorkingDateService workingDate;
  late ExportModel export;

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
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    sync = SyncDao(db);
    collections = CollectionDao(db);
    workingDate = WorkingDateService(await SharedPreferences.getInstance());
    await sync.replaceRegisterData(registerId: 1, export: export);
  });

  tearDown(() => db.close());

  /// The export as the server sends it after member 514 paid 500 off loan 13.
  ExportModel afterPayment() => export.copyWith(
    members: [
      for (final m in export.members!)
        m.memberId == 514
            ? m.copyWith(
                loans: [
                  for (final l in m.loans)
                    l.summaryId == 13 ? l.copyWith(due: l.due - 500) : l,
                ],
              )
            : m,
    ],
  );

  SheetMember member514(CollectionSheetState state) =>
      state.members.firstWhere((m) => m.member.id == 514);

  double due13(CollectionSheetState state) =>
      member514(state).loans.firstWhere((l) => l.summaryId == 13).due;

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 50));

  test('a re-download updates the dues of an open sheet', () async {
    final cubit = CollectionSheetCubit(sync, collections, workingDate);
    await cubit.load(24);
    await settle();
    final before = due13(cubit.state);

    await sync.replaceRegisterData(registerId: 1, export: afterPayment());
    await settle();

    expect(due13(cubit.state), before - 500);
    await cubit.close();
  });

  test('a member removed by the re-download leaves the open sheet', () async {
    final cubit = CollectionSheetCubit(sync, collections, workingDate);
    await cubit.load(24);
    await settle();
    expect(cubit.state.members.any((m) => m.member.id == 514), isTrue);

    await sync.replaceRegisterData(
      registerId: 1,
      export: export.copyWith(
        members: [
          for (final m in export.members!)
            if (m.memberId != 514) m,
        ],
      ),
    );
    await settle();

    expect(cubit.state.members.any((m) => m.member.id == 514), isFalse);
    await cubit.close();
  });

  test(
    'a collection recorded today survives the re-download on the sheet',
    () async {
      final cubit = CollectionSheetCubit(sync, collections, workingDate);
      await cubit.load(24);
      await collections.saveCollection(
        payload: CollectionPayload(
          officeId: 93,
          groupId: 24,
          memberId: 514,
          transactionDate: workingDate.current,
          loans: const [
            LoanCollection(loanSummaryId: 13, collectionAmount: 500),
          ],
        ),
        registerId: 1,
      );
      await settle();
      expect(member514(cubit.state).isCollected, isTrue);

      await sync.replaceRegisterData(registerId: 1, export: afterPayment());
      await settle();

      // Today's record is the officer's work, not server data: it stays.
      expect(member514(cubit.state).isCollected, isTrue);
      expect(member514(cubit.state).collection!.totalAmount, 500);
      await cubit.close();
    },
  );

  test('once uploaded, the member shows server figures, not the upload', () async {
    final cubit = CollectionSheetCubit(sync, collections, workingDate);
    await cubit.load(24);
    final outboxId = await collections.saveCollection(
      payload: CollectionPayload(
        officeId: 93,
        groupId: 24,
        memberId: 514,
        transactionDate: workingDate.current,
        compulsorySavingCollectionAmount: 100,
      ),
      registerId: 1,
    );
    await settle();
    expect(member514(cubit.state).uploadStatus, OutboxStatus.pending);

    final key = (await (db.select(
      db.outboxEntries,
    )..where((t) => t.id.equals(outboxId))).getSingle()).idempotencyKey;
    await collections.markSynced([key]);
    await settle();

    // The server owns it now: the row shows what the member owes, the form
    // opens fresh, and the group's totals count only what is still waiting.
    expect(member514(cubit.state).isCollected, isFalse);
    expect(member514(cubit.state).uploadStatus, isNull);
    expect(cubit.state.collectedCount, 0);
    expect(cubit.state.collectedAmount, 0);
    await cubit.close();
  });
}
