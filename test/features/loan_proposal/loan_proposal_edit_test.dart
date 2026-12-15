import 'dart:convert';
import 'dart:io';

import 'package:coast_mfi/config/l10n/app_localizations.dart';
import 'package:coast_mfi/config/theme/app_theme.dart';
import 'package:coast_mfi/core/database/app_database.dart';
import 'package:coast_mfi/core/database/daos/outbox_edit.dart';
import 'package:coast_mfi/core/database/daos/submission_dao.dart';
import 'package:coast_mfi/core/database/daos/sync_dao.dart';
import 'package:coast_mfi/core/database/tables/outbox_tables.dart';
import 'package:coast_mfi/core/di/injection.dart';
import 'package:coast_mfi/core/network/api_envelope.dart';
import 'package:coast_mfi/core/services/working_date_service.dart';
import 'package:coast_mfi/features/loan_proposal/domain/entities/loan_proposal_payload.dart';
import 'package:coast_mfi/features/loan_proposal/presentation/cubit/loan_proposal_cubit.dart';
import 'package:coast_mfi/features/loan_proposal/presentation/screens/loan_proposal_screen.dart';
import 'package:coast_mfi/features/sync/data/models/export_models.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Editing a loan proposal still waiting in the upload queue.
void main() {
  /// Exactly what `LoanProposalCubit.submit` queued before the payload class
  /// existed — proposals already on officers' phones look like this.
  final legacy = <String, dynamic>{
    'groupId': 24,
    'memberId': 514,
    'memberCode': '03120',
    'componentId': 3,
    'purposeId': 1,
    'proposedAmount': 50000.0,
    'employment': {'selfFullMale': 1, 'wagePartFemale': 2},
    'guarantors': <Map<String, String>>[],
    'notes': 'Second cow',
  };

  group('the queued shape', () {
    test('[TASK-004] T01 today\'s exact map round-trips unchanged', () {
      final again = LoanProposalPayload.fromJson(
        jsonDecode(jsonEncode(legacy)) as Map<String, dynamic>,
      ).toJson();
      expect(jsonDecode(jsonEncode(again)), jsonDecode(jsonEncode(legacy)));
      expect(again.keys, legacy.keys);
    });

    test('[TASK-004] T02 reads text ids and a missing note', () {
      final p = LoanProposalPayload.fromJson({
        'groupId': '24',
        'memberId': '514',
        'componentId': '3',
        'purposeId': '1',
        'proposedAmount': '50000',
      });
      expect(p.memberId, 514);
      expect(p.proposedAmount, 50000);
      expect(p.notes, isNull);
      expect(p.guarantors, isEmpty);
    });
  });

  late AppDatabase db;
  late SyncDao sync;
  late SubmissionDao submissions;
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
    submissions = SubmissionDao(db);
    workingDate = WorkingDateService(await SharedPreferences.getInstance());
    await sync.replaceRegisterData(registerId: 1, export: export);
  });

  tearDown(() => db.close());

  /// A real component and purpose from the capture, so the ids resolve.
  Future<Map<String, dynamic>> realProposal() async {
    final component = (await sync.allComponents()).first;
    final purpose = (await sync.allPurposes()).first;
    return {...legacy, 'componentId': component.id, 'purposeId': purpose.id};
  }

  Future<int> queue(Map<String, dynamic> payload) => submissions.enqueue(
    type: OutboxType.loanProposal,
    payload: payload,
    workingDate: DateTime(2026, 8, 1),
  );

  LoanProposalCubit cubit() =>
      LoanProposalCubit(sync, submissions, workingDate);

  group('the cubit', () {
    test(
      '[TASK-004] T03 selects every queued choice and keeps the figures',
      () async {
        final payload = await realProposal();
        final id = await queue(payload);
        final c = cubit();
        await c.load();

        await c.loadQueued(id);

        expect(c.state.isEditingQueued, isTrue);
        expect(c.state.group?.id, 24);
        expect(c.state.member?.id, 514);
        expect(c.state.component?.id, payload['componentId']);
        expect(c.state.purpose?.id, payload['purposeId']);
        expect(c.state.missing, isEmpty);
        expect(c.state.queued?.proposedAmount, 50000);
        expect(c.state.queued?.notes, 'Second cow');
        await c.close();
      },
    );

    test(
      '[TASK-004] T04 a component no longer stored is reported, left empty',
      () async {
        final id = await queue({
          ...await realProposal(),
          'componentId': 999999,
        });
        final c = cubit();
        await c.load();

        await c.loadQueued(id);

        expect(c.state.component, isNull);
        expect(c.state.missing, {ProposalItem.component});
        await c.close();
      },
    );

    test('[TASK-004] T05 saving replaces the same row in place', () async {
      final id = await queue(await realProposal());
      final before = (await db.select(db.outboxEntries).get()).single;
      final c = cubit();
      await c.load();
      await c.loadQueued(id);

      final outcome = await c.submit(
        proposedAmount: 60000,
        employment: const {'selfFullMale': 2},
        guarantors: const [],
        notes: 'Two cows',
      );

      expect(outcome, EditOutcome.done);
      final rows = await db.select(db.outboxEntries).get();
      expect(rows, hasLength(1));
      final after = rows.single;
      expect(after.id, before.id);
      expect(after.createdAt, before.createdAt);
      expect(after.workingDate, before.workingDate);
      final sent = jsonDecode(after.payloadJson) as Map<String, dynamic>;
      expect(sent['proposedAmount'], 60000);
      expect(sent['notes'], 'Two cows');
      await c.close();
    });

    test('[TASK-004] T06 refused once the entry is uploaded', () async {
      final id = await queue(await realProposal());
      final c = cubit();
      await c.load();
      await c.loadQueued(id);
      await (db.update(db.outboxEntries)..where((t) => t.id.equals(id))).write(
        const OutboxEntriesCompanion(status: Value(OutboxStatus.synced)),
      );
      final before = (await db.select(db.outboxEntries).get()).single;

      final outcome = await c.submit(
        proposedAmount: 1,
        employment: const {},
        guarantors: const [],
      );

      expect(outcome, EditOutcome.uploaded);
      expect(
        (await db.select(db.outboxEntries).get()).single.payloadJson,
        before.payloadJson,
      );
      await c.close();
    });

    test('a new proposal still goes on the queue as before', () async {
      final c = cubit();
      await c.load();
      await c.selectGroup(
        (await sync.allGroups()).firstWhere((g) => g.id == 24),
      );
      await c.selectMember(c.state.members.firstWhere((m) => m.id == 514));
      c
        ..selectComponent((await sync.allComponents()).first)
        ..selectPurpose((await sync.allPurposes()).first);

      expect(
        await c.submit(
          proposedAmount: 50000,
          employment: const {},
          guarantors: const [],
        ),
        EditOutcome.done,
      );
      final row = (await db.select(db.outboxEntries).get()).single;
      expect(row.type, OutboxType.loanProposal);
      expect((jsonDecode(row.payloadJson) as Map).keys, legacy.keys);
      await c.close();
    });
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets(
      '[TASK-004] T07 the screen opens titled for editing, amount filled, at ${scale}x',
      (tester) async {
        final id = await tester.runAsync(
          () async => queue(await realProposal()),
        );
        await getIt.reset();
        getIt.registerFactory<LoanProposalCubit>(cubit);
        addTearDown(getIt.reset);

        tester.view.physicalSize = const Size(320, 900);
        tester.view.devicePixelRatio = 1.0;
        tester.view.padding = const FakeViewPadding(top: 30, bottom: 24);
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            theme: buildAppTheme(isBangla: false),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: LoanProposalScreen(outboxId: id),
          ),
        );
        for (var i = 0; i < 5; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pump();
        }
        await tester.pumpAndSettle();

        expect(find.text('Edit queued proposal'), findsOneWidget);
        // The amount sits below the fold; the list builds it once scrolled.
        await tester.scrollUntilVisible(
          find.text('50000'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('50000'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
