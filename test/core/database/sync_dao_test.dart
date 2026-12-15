import 'dart:convert';
import 'dart:io';

import 'package:coast_mfi/core/database/app_database.dart';
import 'package:coast_mfi/core/database/daos/sync_dao.dart';
import 'package:coast_mfi/core/network/api_envelope.dart';
import 'package:coast_mfi/features/collection/domain/entities/member_collection_form.dart';
import 'package:coast_mfi/features/sync/data/models/export_models.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Exercises the sync DAO against the real captured export, in memory.
///
/// Using the actual 418-member payload rather than a hand-built stub means
/// these tests cover the awkward rows too — the member with no `generalSaving`,
/// the loan with a negative `due`, and the group whose coordinates arrive as
/// strings.
void main() {
  late AppDatabase db;
  late SyncDao dao;
  late ExportModel export;

  late List<RegisterModel> registerList;

  setUpAll(() {
    ExportModel decode(String path) {
      final json =
          jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
      return ApiEnvelope.fromJson<ExportModel>(
        json,
        (data) => ExportModel.fromJson(data as Map<String, dynamic>),
      ).data!;
    }

    export = decode('test/fixtures/export_register_1.json');
    registerList = decode('test/fixtures/export_registers.json').registers!;
  });

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = SyncDao(db);
    await dao.upsertRegisters(registerList);
  });

  tearDown(() => db.close());

  test('stores the register list including the non-contiguous id', () async {
    final rows = await dao.allRegisters();
    expect(rows.map((r) => r.id).toList()..sort(), [1, 2, 3, 4, 7]);
    expect(rows.every((r) => r.lastSyncedAt == null), isTrue);
  });

  test('lands a full register export', () async {
    await dao.replaceRegisterData(registerId: 1, export: export);

    expect(await db.select(db.groups).get(), hasLength(15));
    expect(await db.select(db.members).get(), hasLength(418));
    expect(await db.select(db.memberLoans).get(), hasLength(360));
    expect(await db.select(db.memberReports).get(), hasLength(1769));
    expect(await db.select(db.loanComponents).get(), hasLength(22));
    expect(await db.select(db.loanPurposes).get(), hasLength(131));
  });

  test('records lastSyncedAt and the server transactionDate', () async {
    await dao.replaceRegisterData(registerId: 1, export: export);

    final register = (await dao.allRegisters()).firstWhere((r) => r.id == 1);
    expect(register.lastSyncedAt, isNotNull);
    expect(register.transactionDate, DateTime(2026, 6, 10));
  });

  test('preserves a negative due rather than clamping it', () async {
    await dao.replaceRegisterData(registerId: 1, export: export);

    final loans = await dao.loansFor(1438);
    expect(loans.any((l) => l.due == -2000), isTrue);
  });

  test('tolerates the member with no generalSaving', () async {
    await dao.replaceRegisterData(registerId: 1, export: export);

    final rows = await db.select(db.members).get();
    final without = rows.where((m) => m.compulsorySummaryId == null);
    expect(without, hasLength(1));
  });

  test('re-syncing replaces rather than duplicating', () async {
    await dao.replaceRegisterData(registerId: 1, export: export);
    await dao.replaceRegisterData(registerId: 1, export: export);

    // A merge-based sync would double these; a stale member who left the
    // register would also linger and keep appearing on the collection sheet.
    expect(await db.select(db.members).get(), hasLength(418));
    expect(await db.select(db.memberLoans).get(), hasLength(360));
    expect(await db.select(db.memberReports).get(), hasLength(1769));
  });

  test(
    'an empty export clears the register instead of leaving stale rows',
    () async {
      await dao.replaceRegisterData(registerId: 1, export: export);
      await dao.replaceRegisterData(
        registerId: 1,
        export: const ExportModel(groups: [], members: []),
      );

      expect(await db.select(db.members).get(), isEmpty);
      expect(await db.select(db.groups).get(), isEmpty);
      // Reference data is shared across registers, so it must survive.
      expect(await db.select(db.loanComponents).get(), hasLength(22));
    },
  );

  group('member search', () {
    setUp(() => dao.replaceRegisterData(registerId: 1, export: export));

    test('finds by name', () async {
      final results = await dao.searchMembers('Rina Akter');
      expect(results.map((m) => m.id), contains(514));
    });

    test('finds by member code', () async {
      final results = await dao.searchMembers('03120');
      expect(results.single.name, 'Rina Akter');
    });

    test('finds by phone number', () async {
      final results = await dao.searchMembers('01870560876');
      expect(results.single.id, 514);
    });

    test('returns nothing for an unmatched term', () async {
      expect(await dao.searchMembers('zzzznotamember'), isEmpty);
    });
  });

  test('members in a group come back ordered by code', () async {
    await dao.replaceRegisterData(registerId: 1, export: export);

    final rows = await dao.membersInGroup(24);
    expect(rows, isNotEmpty);
    final codes = rows.map((m) => m.code).toList();
    expect(codes, orderedEquals(List.of(codes)..sort()));
  });

  test('all members come back ordered by name', () async {
    await dao.replaceRegisterData(registerId: 1, export: export);

    final rows = await dao.allMembers();
    expect(rows, hasLength(418));
    final names = rows.map((m) => m.name).toList();
    expect(names, orderedEquals(List.of(names)..sort()));
  });

  test('upsertGroups inserts groups into database even without registerId', () async {
    await dao.upsertGroups(const [
      GroupModel(groupId: 201, groupName: 'Discovery Group A'),
      GroupModel(groupId: 202, groupName: 'Discovery Group B'),
    ]);

    final allGroups = await dao.allGroups();
    expect(allGroups.map((g) => g.name), containsAll(['Discovery Group A', 'Discovery Group B']));
  });

  test('upsertMembers inserts members into database even without registerId', () async {
    await dao.upsertMembers(const [
      ExportMemberModel(
        memberId: 5001,
        groupId: 201,
        memberCode: 'M-5001',
        memberName: 'Discovery Member One',
      ),
      ExportMemberModel(
        memberId: 5002,
        groupId: 201,
        memberCode: 'M-5002',
        memberName: 'Discovery Member Two',
      ),
    ]);

    final allMembers = await dao.allMembers();
    expect(
      allMembers.map((m) => m.name),
      containsAll(['Discovery Member One', 'Discovery Member Two']),
    );
  });

  test(
    'a termSavings item is stored as JSON the DPS parser can read',
    () async {
      // The live server has never sent one; this is the vendor spec's shape.
      const item = {
        'summaryId': 901,
        'accountNo': 'TS-0042',
        'Target': 500,
        'Amount': 2000,
      };
      final withDps = export.copyWith(
        members: [
          for (final m in export.members ?? const <ExportMemberModel>[])
            m.memberId == 514 ? m.copyWith(termSavings: [item]) : m,
        ],
      );
      await dao.replaceRegisterData(registerId: 1, export: withDps);

      final rows = await dao.termSavingsFor(514);
      expect(jsonDecode(rows.single.rawJson), item);

      final dps = DpsHolding.fromRaw(rows.single.rawJson)!;
      expect(dps.summaryId, 901);
      expect(dps.target, 500);
      expect(dps.balance, 2000);
    },
  );
}

