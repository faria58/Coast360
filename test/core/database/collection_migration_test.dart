

import 'dart:io';
import 'package:coast_mfi/core/database/app_database.dart';
import 'package:coast_mfi/core/database/daos/collection_dao.dart';
import 'package:coast_mfi/features/collection/domain/entities/collection_payload.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  late AppDatabase db;
  late CollectionDao dao;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = CollectionDao(db);
  });

  tearDown(() => db.close());

  CollectionPayload refunded({
    double compulsoryRefund = 131.50,
    double voluntaryRefund = 40.25,
  }) =>
      CollectionPayload(
        officeId: 93,
        groupId: 24,
        memberId: 514,
        transactionDate: DateTime(2026, 9, 23),
        collectionType: 'R',
        compulsorySavingSummaryId: 343,
        compulsorySavingCollectionAmount: 217,
        compulsorySavingRefund: compulsoryRefund,
        volunteerSavingSummaryId: 344,
        volunteerSavingCollectionAmount: 20,
        volunteerSavingRefund: voluntaryRefund,
        loans: [
          LoanCollection(
            loanSummaryId: 13,
            collectionAmount: 500,
            rebateAmount: 0,
          ),
        ],
        dps: const [],
      );

  test('refunds written through the DAO come straight back out', () async {
    await dao.saveCollection(
      payload: refunded(),
      registerId: 1,
    );

    final row = await (db.select(db.collectionRecords)
          ..where((t) => t.memberId.equals(514)))
        .getSingle();
    expect(row.totalAmount, 737);
    expect(row.compulsorySaving, 217);
    expect(row.voluntarySaving, 20);
    expect(row.compulsorySavingRefund, 131.50);
    expect(row.voluntarySavingRefund, 40.25);
  });

  test('an empty refund records a zero, not a null', () async {
    await dao.saveCollection(
      payload: refunded(compulsoryRefund: 0, voluntaryRefund: 0),
      registerId: 1,
    );

    final rows = await (db.select(db.collectionRecords)
          ..where((t) => t.memberId.equals(514)))
        .get();
    expect(rows, hasLength(1));
    expect(rows.single.compulsorySavingRefund, 0);
    expect(rows.single.voluntarySavingRefund, 0);
  });

  test('re-doing a member keeps the refund from the newest visit', () async {
    await dao.saveCollection(
      payload: refunded(compulsoryRefund: 50),
      registerId: 1,
    );
    await dao.saveCollection(
      payload: refunded(compulsoryRefund: 131.50),
      registerId: 1,
    );

    final rows = await (db.select(db.collectionRecords)
          ..where((t) => t.memberId.equals(514)))
        .get();
    expect(rows, hasLength(1));
    expect(rows.single.compulsorySavingRefund, 131.50);
  });

  test('a v1 database upgrades in place, refunds default to zero, nothing is '
      'dropped', () async {
    final file = File('${Directory.systemTemp.path}/coast_v1_${DateTime.now().millisecondsSinceEpoch}.db');
    final legacy = sqlite.sqlite3.open(file.path);
    legacy.execute('PRAGMA foreign_keys = OFF');
    legacy.execute('''
      CREATE TABLE collection_records (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        outbox_id INTEGER,
        member_id INTEGER NOT NULL,
        group_id INTEGER NOT NULL,
        register_id INTEGER NOT NULL,
        office_id INTEGER NOT NULL,
        working_date INTEGER NOT NULL,
        compulsory_saving REAL NOT NULL DEFAULT 0,
        voluntary_saving REAL NOT NULL DEFAULT 0,
        loan_amount REAL NOT NULL DEFAULT 0,
        term_saving_amount REAL NOT NULL DEFAULT 0,
        total_amount REAL NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
    legacy.execute('PRAGMA user_version = 1');
    legacy.execute(
      'INSERT INTO collection_records '
      '(member_id, group_id, register_id, office_id, working_date, '
      'compulsory_saving, voluntary_saving, loan_amount, term_saving_amount, '
      'total_amount, created_at) VALUES '
      '(514, 24, 1, 93, 1782345600000, 217, 20, 500, 0, 737, 1782345600000)',
    );
    legacy.close();

    final db = AppDatabase.forTesting(
      NativeDatabase(file),
    );
    addTearDown(() async {
      await db.close();
      if (file.existsSync()) {
        try {
          file.deleteSync();
        } catch (_) {}
      }
    });

    final version = (await db
            .customSelect('PRAGMA user_version')
            .getSingle())
        .read<int>('user_version');
    expect(version, 3);

    final row = await (db.select(db.collectionRecords)
          ..where((t) => t.memberId.equals(514)))
        .getSingle();
    expect(row.totalAmount, 737);
    expect(row.compulsorySaving, 217);
    expect(row.compulsorySavingRefund, 0);
    expect(row.voluntarySavingRefund, 0);
  });
}
