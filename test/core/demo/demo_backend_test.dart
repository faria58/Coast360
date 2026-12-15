import 'dart:convert';
import 'dart:io';

import 'package:coast_mfi/core/demo/demo_backend.dart';
import 'package:coast_mfi/core/demo/demo_interceptor.dart';
import 'package:coast_mfi/core/resources/failure.dart';
import 'package:coast_mfi/features/authentication/data/data_sources/remote/auth_remote_data_source.dart';
import 'package:coast_mfi/features/collection/domain/entities/member_collection_form.dart';
import 'package:coast_mfi/features/member_entry/data/data_sources/remote/member_remote_data_source.dart';
import 'package:coast_mfi/features/sync/data/data_sources/remote/sync_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Demo mode answers every request on the device. These drive the app's real
/// data sources through it, so what is pinned is that the app's own parsing
/// accepts the demo replies — and that nothing is ever passed to the network.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late DemoBackend backend;
  var online = true;

  Dio client() => Dio(
    BaseOptions(
      // A host that cannot resolve: if a request ever got past the demo
      // interceptor, the test would fail with a connection error.
      baseUrl: 'https://demo.invalid:802/api/v1/',
      validateStatus: (_) => true,
    ),
  )..interceptors.add(DemoInterceptor(backend, isOnline: () async => online));

  setUp(() {
    online = true;
    backend = DemoBackend(latency: Duration.zero);
  });

  group('sign-in', () {
    test('any user id signs in, with the Micro Finance module', () async {
      final result = await AuthRemoteDataSource(
        client(),
      ).login(userId: '1234', password: 'anything');
      final login = result.getRight().toNullable()!;
      expect(login.refreshToken, startsWith('demo-login-token'));
      expect(login.modules.single.moduleName, 'Micro Finance');
    });

    test(
      'the password "wrong" is the server\'s wrong-password reply',
      () async {
        final result = await AuthRemoteDataSource(
          client(),
        ).login(userId: '4899', password: 'wrong');
        expect(result.getLeft().toNullable()!.message, 'Wrong password.');
      },
    );
  });

  group('register download', () {
    test('lists the non-contiguous registers', () async {
      await AuthRemoteDataSource(client()).login(userId: 'x', password: 'y');
      final regs = await SyncRemoteDataSource(client()).fetchRegisters();
      expect(regs.getRight().toNullable()!.map((r) => r.registerId), [
        1,
        2,
        3,
        4,
        7,
      ]);
    });

    test('a CDO gets no registers, as on the live server', () async {
      await AuthRemoteDataSource(client()).login(userId: '7700', password: 'y');
      final regs = await SyncRemoteDataSource(client()).fetchRegisters();
      expect(regs.getRight().toNullable(), isEmpty);
    });

    test('a CDO discovery carries every group and member', () async {
      await AuthRemoteDataSource(client()).login(userId: '7700', password: 'y');
      final discovery = (await SyncRemoteDataSource(client()).fetchDiscovery())
          .getRight()
          .toNullable()!;
      expect(discovery.registers, isNull);
      expect(discovery.groups, isNotEmpty);
      expect(discovery.members, isNotEmpty);
    });

    test(
      'register 1 parses, with fake identities and the added extras',
      () async {
        final export = (await SyncRemoteDataSource(
          client(),
        ).fetchRegister(1)).getRight().toNullable()!;
        final members = export.members ?? const [];
        expect(members, hasLength(418));

        // Member 514 is "Rina Akter" with a real phone number in the capture.
        final captured =
            jsonDecode(
                  File(
                    'test/fixtures/export_register_1.json',
                  ).readAsStringSync(),
                )
                as Map<String, dynamic>;
        final real = ((captured['data'] as Map)['members'] as List)
            .cast<Map<String, dynamic>>()
            .firstWhere((m) => m['memberId'] == 514);
        final demo = members.firstWhere((m) => m.memberId == 514);
        expect(demo.memberName, isNot(real['memberName']));
        expect(demo.contactNoOwn, isNot(real['contactNoOwn']));
        // Figures are untouched.
        expect(
          demo.generalSaving?.compulsoryAmount,
          (real['generalSaving'] as Map)['compulsoryAmount'],
        );

        final loans = members.expand((m) => m.loans).toList();
        expect(loans.where((l) => l.target != null), isNotEmpty);
        expect(loans.where((l) => l.realizableAmount != null), isNotEmpty);

        // DPS in the vendor spec's shape, readable by the collection form.
        final holdings = [
          for (final m in members)
            for (final t in m.termSavings) DpsHolding.fromRaw(jsonEncode(t)),
        ];
        expect(
          holdings.whereType<DpsHolding>().length,
          greaterThanOrEqualTo(16),
        );
        // The one FDR in the data is not taken for a DPS.
        expect(holdings.where((h) => h == null), hasLength(1));
      },
    );

    test('register 7 is a second register whose ids do not collide', () async {
      final r1 = (await SyncRemoteDataSource(
        client(),
      ).fetchRegister(1)).getRight().toNullable()!;
      final r7 = (await SyncRemoteDataSource(
        client(),
      ).fetchRegister(7)).getRight().toNullable()!;
      final ids1 = {for (final m in r1.members!) m.memberId};
      expect(r7.members, isNotEmpty);
      expect(r7.members!.where((m) => ids1.contains(m.memberId)), isEmpty);
    });

    test('a register with no data is an empty 200, like the server', () async {
      final export = (await SyncRemoteDataSource(
        client(),
      ).fetchRegister(2)).getRight().toNullable()!;
      expect(export.members, isEmpty);
    });
  });

  group('member entry', () {
    test(
      'the register download carries the form lookups and locations',
      () async {
        final export = (await SyncRemoteDataSource(
          client(),
        ).fetchRegister(1)).getRight().toNullable()!;
        expect(export.occupation, isNotEmpty);
        expect(export.academicQualification, isNotEmpty);
        final geo = export.geolocations!;
        expect(geo.where((g) => g.parentId == null), hasLength(8));
        // Every non-division location hangs off a location that exists.
        final ids = {for (final g in geo) g.geoLocationId};
        expect(
          geo.where((g) => g.parentId != null && !ids.contains(g.parentId)),
          isEmpty,
        );
      },
    );

    test('member/add echoes the member', () async {
      final added = await MemberRemoteDataSource(
        client(),
      ).addMember({'memberName': 'Ayesha Begum'});
      expect(added.getRight().toNullable()!['memberName'], 'Ayesha Begum');
    });
  });

  test('collection upload answers per member', () async {
    final response = await client().post<dynamic>(
      'collection/bulk',
      data: [
        {'memberId': 514},
        {'memberId': 515},
      ],
    );
    final items = (response.data as Map)['data'] as List;
    expect(items.map((i) => (i as Map)['memberId']), [514, 515]);
    expect(items.every((i) => (i as Map)['statuscode'] == 200), isTrue);
  });

  test('an unknown route is a local 404, never the network', () async {
    final response = await client().get<dynamic>('not/a/route');
    expect(response.statusCode, 404);
  });

  test('with no network interface, requests fail as offline', () async {
    online = false;
    final regs = await SyncRemoteDataSource(client()).fetchRegisters();
    expect(regs.getLeft().toNullable()!.kind, FailureKind.offline);
  });
}
