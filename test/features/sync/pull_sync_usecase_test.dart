import 'dart:convert';
import 'dart:io';

import 'package:coast_mfi/core/database/app_database.dart';
import 'package:coast_mfi/core/database/daos/lookup_dao.dart';
import 'package:coast_mfi/core/database/daos/sync_dao.dart';
import 'package:coast_mfi/core/network/api_envelope.dart';
import 'package:coast_mfi/core/resources/failure.dart';
import 'package:coast_mfi/core/services/working_date_service.dart';
import 'package:coast_mfi/features/sync/data/data_sources/remote/sync_remote_data_source.dart';
import 'package:coast_mfi/features/sync/data/models/export_models.dart';
import 'package:coast_mfi/features/sync/domain/entities/sync_progress.dart';
import 'package:coast_mfi/features/sync/domain/usecases/pull_sync_usecase.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockRemote extends Mock implements SyncRemoteDataSource {}

/// Covers the guards that exist because of how this API actually behaves.
/// Each test here maps to a way a naive implementation loses data silently.
void main() {
  late _MockRemote remote;
  late AppDatabase db;
  late SyncDao dao;
  late LookupDao lookupDao;
  late WorkingDateService workingDate;
  late PullSyncUsecase pull;
  late ExportModel fullExport;
  late List<RegisterModel> liveRegisters;

  setUpAll(() {
    ExportModel decode(String path) {
      final json =
          jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
      return ApiEnvelope.fromJson<ExportModel>(
        json,
        (data) => ExportModel.fromJson(data as Map<String, dynamic>),
      ).data!;
    }

    fullExport = decode('test/fixtures/export_register_1.json');
    liveRegisters = decode('test/fixtures/export_registers.json').registers!;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    workingDate = WorkingDateService(prefs);
    remote = _MockRemote();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = SyncDao(db);
    lookupDao = LookupDao(db);
    pull = PullSyncUsecase(remote, dao, workingDate, lookupDao: lookupDao);
    when(() => remote.fetchDiscovery()).thenAnswer(
      (_) async => (await remote.fetchRegisters()).map(
        (regs) => ExportModel(registers: regs),
      ),
    );
  });

  tearDown(() => db.close());

  test('discovery saves the register list but downloads no register', () async {
    // Discovery is a mapping call, not a download: it records which registers
    // exist (the live account returns 1, 2, 3, 4, 7) and stops. Downloading one
    // is a separate, deliberate action so mapping a route does not pull ~664 KB
    // per register over a rural connection.
    when(
      () => remote.fetchRegisters(),
    ).thenAnswer((_) async => right(liveRegisters));

    final progress = await pull().last;

    expect(progress.finished, isTrue);
    expect(
      progress.registers.map((r) => r.registerId).toList()..sort(),
      [1, 2, 3, 4, 7],
    );
    expect(await dao.allRegisters(), hasLength(5));
    verifyNever(() => remote.fetchRegister(any()));
  });

  test('an empty register does not wipe data already on the device', () async {
    // An unknown registerId returns 200 with empty collections, which is
    // indistinguishable from a genuinely empty branch. Overwriting local data
    // with that would delete a working snapshot over a server-side typo.
    when(
      () => remote.fetchRegister(1),
    ).thenAnswer((_) async => right(fullExport));
    await pull
        .callForRegister(registerId: 1, registerName: 'Reg-01')
        .drain<void>();
    expect(await db.select(db.members).get(), hasLength(418));

    when(() => remote.fetchRegister(1)).thenAnswer(
      (_) async => right(const ExportModel(groups: [], members: [])),
    );
    final progress = await pull
        .callForRegister(registerId: 1, registerName: 'Reg-01')
        .last;

    expect(await db.select(db.members).get(), hasLength(418));
    expect(progress.registers.single.outcome, RegisterSyncOutcome.empty);
    expect(progress.empties, hasLength(1));
  });

  test('a register download that fails is reported, not thrown', () async {
    when(() => remote.fetchRegister(3)).thenAnswer(
      (_) async => left(Failure(message: 'boom', kind: FailureKind.offline)),
    );

    final progress = await pull
        .callForRegister(registerId: 3, registerName: 'Reg-03')
        .last;

    expect(progress.finished, isTrue);
    expect(progress.registers.single.outcome, RegisterSyncOutcome.failed);
    expect(progress.failed.single.registerId, 3);
  });

  test('an account with no registers is an empty state, not a failure',
      () async {
    // Account 7700 (a Credit and Development Officer at office 99) gets
    // `registers: null` with HTTP 200 — the account exists and signs in, it
    // just has nothing provisioned. Reporting that as a server error sends the
    // officer to retry something that cannot succeed.
    when(() => remote.fetchRegisters()).thenAnswer((_) async => right([]));

    final progress = await pull().last;

    expect(progress.finished, isTrue);
    expect(progress.noRegistersAssigned, isTrue);
    expect(progress.failed, isEmpty);
    verifyNever(() => remote.fetchRegister(any()));
  });

  test('saves discovery members into database when discovery contains members',
      () async {
    when(() => remote.fetchDiscovery()).thenAnswer(
      (_) async => right(
        const ExportModel(
          registers: [],
          members: [
            ExportMemberModel(
              memberId: 9001,
              groupId: 10,
              memberCode: 'CDO-001',
              memberName: 'CDO Discovered Member',
            ),
          ],
        ),
      ),
    );

    final progress = await pull().last;

    expect(progress.finished, isTrue);
    // No registers, but members arrived — so this is a field account, not an
    // empty one. The Sync screen must not show the "no registers" notice.
    expect(progress.noRegistersAssigned, isFalse);
    expect(progress.discoveredMembers, 1);
    final stored = await db.select(db.members).get();
    expect(stored.map((m) => m.name), contains('CDO Discovered Member'));
  });

  test('a failed discovery stops the pull entirely', () async {
    // Without the discovery answer there is nothing safe to request or record.
    when(() => remote.fetchRegisters()).thenAnswer(
      (_) async =>
          left(Failure(message: 'no network', kind: FailureKind.offline)),
    );

    final progress = await pull().last;

    expect(progress.finished, isTrue);
    expect(progress.failed, hasLength(1));
    verifyNever(() => remote.fetchRegister(any()));
  });

  test('a single-register download emits downloading then done', () async {
    when(
      () => remote.fetchRegister(1),
    ).thenAnswer((_) async => right(fullExport));

    final outcomes = await pull
        .callForRegister(registerId: 1, registerName: 'Reg-01')
        .map((p) => p.registers.single.outcome)
        .toList();

    // Downloading must be observable — a ~2s wait with no feedback reads as a
    // frozen app.
    expect(outcomes, contains(RegisterSyncOutcome.downloading));
    expect(outcomes.last, RegisterSyncOutcome.done);
  });

  test('discovery records the register list on the device', () async {
    when(
      () => remote.fetchRegisters(),
    ).thenAnswer((_) async => right(liveRegisters));

    await pull().drain<void>();

    // Discovery alone leaves the officer able to see which registers exist and
    // download them one at a time.
    final stored = await dao.allRegisters();
    expect(stored.map((r) => r.id).toList()..sort(), [1, 2, 3, 4, 7]);
  });

  test('populates lookups and working date even when registers is null/empty', () async {
    final discoveryModel = ExportModel(
      transactionDate: '2026-08-16T00:00:00',
      registers: null,
      maritalStatus: const [
        {'text': 'Married', 'value': 'M', 'selected': false},
        {'text': 'Unmarried', 'value': 'U', 'selected': false},
      ],
      gender: const [
        {'text': 'Male', 'value': 'M', 'selected': false},
        {'text': 'Female', 'value': 'F', 'selected': false},
      ],
      academicQualification: const [
        {'text': 'Pre_Primary', 'value': 1, 'selected': false},
      ],
      remarks: const [
        {'text': 'Freedom_Fighter', 'value': 1, 'selected': false},
      ],
      occupation: const [
        {'text': 'Farmer', 'value': 1, 'selected': false},
      ],
      groups: const [
        GroupModel(groupId: 101, groupName: 'North Group'),
        GroupModel(groupId: 102, groupName: 'South Group'),
      ],
      geolocations: const [
        GeoLocationModel(
          geoLocationId: 1,
          geoLocationType: 1,
          geoLocationCode: '10',
          geoLocationName: 'Barishal',
          parentId: null,
          isActive: true,
        ),
        GeoLocationModel(
          geoLocationId: 9,
          geoLocationType: 2,
          geoLocationCode: '1004',
          geoLocationName: 'Barguna',
          parentId: 1,
          isActive: true,
        ),
      ],
    );

    when(() => remote.fetchDiscovery()).thenAnswer((_) async => right(discoveryModel));

    final progress = await pull().last;

    expect(progress.finished, isTrue);
    expect(progress.noRegistersAssigned, isTrue);

    // Working date updated from transactionDate
    expect(workingDate.current, DateTime(2026, 8, 16));

    // Groups populated in SyncDao
    final savedGroups = await dao.allGroups();
    expect(savedGroups.map((g) => g.name), containsAll(['North Group', 'South Group']));

    // Dropdowns populated in LookupDao
    final lookups = await lookupDao.getDropdownData();
    expect(lookups, isNotNull);
    expect(lookups!.categories['division']!.map((d) => d.text), contains('Barishal'));
    expect(lookups.categories['country']!.first.text, 'Bangladesh');
    expect(lookups.categories['occupation']!.first.text, 'Farmer');
    expect(lookups.categories['maritalStatus']!.map((m) => m.text), contains('Unmarried'));
    expect(lookups.categories['gender']!.map((g) => g.text), contains('Male'));
    expect(lookups.categories['academicQualification']!.map((a) => a.text), contains('Pre_Primary'));
    expect(lookups.categories['remarks']!.map((r) => r.text), contains('Freedom_Fighter'));
    expect(lookups.categories['groups']!.map((g) => g.text), containsAll(['North Group', 'South Group']));

    // Geolocations children hierarchy preserved
    final districts = await lookupDao.getGeoChildren(1);
    expect(districts.map((d) => d.text), contains('Barguna'));
  });

  test('a register download with termSavings stores exactly one row and replaces cleanly on re-sync', () async {
    const dpsItem = {
      'summaryId': 2917,
      'accountNo': '162',
      'target': 1000,
      'amount': 2000.0,
    };
    final exportWithDps = ExportModel(
      groups: const [
        GroupModel(groupId: 283, groupName: 'Group 283'),
      ],
      members: [
        const ExportMemberModel(
          memberId: 15985,
          groupId: 283,
          memberCode: '4148300',
          memberName: 'SABIA AKTER',
          termSavings: [dpsItem],
        ),
      ],
    );

    when(() => remote.fetchRegister(11)).thenAnswer((_) async => right(exportWithDps));

    await pull.callForRegister(registerId: 11, registerName: 'Reg-11').drain<void>();

    final rows = await dao.termSavingsFor(15985);
    expect(rows, hasLength(1));
    expect(jsonDecode(rows.single.rawJson), dpsItem);

    // Re-syncing should still replace cleanly and never duplicate
    await pull.callForRegister(registerId: 11, registerName: 'Reg-11').drain<void>();
    final rowsAfterResync = await dao.termSavingsFor(15985);
    expect(rowsAfterResync, hasLength(1));
  });
}
