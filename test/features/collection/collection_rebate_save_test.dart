import 'dart:convert';

import 'package:coast_mfi/core/database/app_database.dart';
import 'package:coast_mfi/core/database/daos/collection_dao.dart';
import 'package:coast_mfi/core/database/daos/sync_dao.dart';
import 'package:coast_mfi/core/services/working_date_service.dart';
import 'package:coast_mfi/features/collection/domain/entities/collection_payload.dart';
import 'package:coast_mfi/features/collection/presentation/cubit/collection_sheet_cubit.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A loan rebate, from the officer's saved form to the queued payload and the
/// daily-sheet record. The rebate payload is unverified against the server, so
/// what is pinned here is that it is carried faithfully, not that it is right.
void main() {
  late AppDatabase db;
  late CollectionDao dao;
  late CollectionSheetCubit cubit;

  final workingDate = DateTime(2026, 8, 3);

  const member = MemberRow(
    id: 514,
    groupId: 24,
    registerId: 1,
    code: '0312514',
    name: 'Rina Akter',
    compulsorySummaryId: 343,
    compulsoryAmount: 217,
    voluntarySummaryId: 344,
    voluntaryAmount: 20,
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = CollectionDao(db);
    cubit = CollectionSheetCubit(
      SyncDao(db),
      dao,
      WorkingDateService(await SharedPreferences.getInstance()),
    );
  });

  tearDown(() async {
    await cubit.close();
    await db.close();
  });

  Future<Map<String, dynamic>> queuedPayload() async {
    final outbox = await db.select(db.outboxEntries).get();
    return jsonDecode(outbox.single.payloadJson) as Map<String, dynamic>;
  }

  test(
    '[TASK-001] T10 a rebated loan posts its rebate, and a zero line is dropped',
    () async {
      await cubit.saveEntry(
        member: const SheetMember(member: member, loans: []),
        row: const RowEntry(
          compulsory: 217,
          voluntary: 20,
          loans: {13: 500, 15: 0},
          rebates: {14: 300},
        ),
        registerId: 1,
        officeId: 93,
        workingDate: workingDate,
      );

      final lines = (await queuedPayload())['loans'] as List<dynamic>;
      expect(
        lines,
        unorderedEquals([
          {
            'loanSummaryId': 13,
            'loanCollectionAmount': 500.0,
            'loanRebateAmount': 0.0,
          },
          {
            'loanSummaryId': 14,
            'loanCollectionAmount': 0.0,
            'loanRebateAmount': 300.0,
          },
        ]),
      );
    },
  );

  test(
    '[TASK-001] T11 the record counts the rebate, and a re-save replaces it',
    () async {
      CollectionPayload payload({required double rebate}) => CollectionPayload(
        officeId: 93,
        groupId: 24,
        memberId: 514,
        transactionDate: workingDate,
        compulsorySavingSummaryId: 343,
        compulsorySavingCollectionAmount: 217,
        loans: [
          const LoanCollection(loanSummaryId: 13, collectionAmount: 500),
          LoanCollection(
            loanSummaryId: 14,
            collectionAmount: 0,
            rebateAmount: rebate,
          ),
        ],
      );

      await dao.saveCollection(payload: payload(rebate: 300), registerId: 1);
      var record = (await db.select(db.collectionRecords).get()).single;
      expect(record.loanAmount, 800);
      expect(record.totalAmount, 1017);
      // The stored parts still add up to the stored total.
      expect(
        record.compulsorySaving +
            record.voluntarySaving +
            record.loanAmount +
            record.termSavingAmount,
        record.totalAmount,
      );

      await dao.saveCollection(payload: payload(rebate: 100), registerId: 1);
      final records = await db.select(db.collectionRecords).get();
      record = records.single;
      expect(record.loanAmount, 600);
      expect(record.totalAmount, 817);
      expect(await dao.pendingEntries(), hasLength(1));
    },
  );
}
