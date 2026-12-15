import 'package:bloc_test/bloc_test.dart';
import 'package:coast_mfi/config/l10n/app_localizations.dart';
import 'package:coast_mfi/config/theme/app_theme.dart';
import 'package:coast_mfi/core/database/app_database.dart';
import 'package:coast_mfi/core/database/daos/lookup_dao.dart';
import 'package:coast_mfi/core/database/daos/submission_dao.dart';
import 'package:coast_mfi/core/database/daos/sync_dao.dart';
import 'package:coast_mfi/core/database/tables/outbox_tables.dart';
import 'package:coast_mfi/core/di/injection.dart';
import 'package:coast_mfi/core/services/working_date_service.dart';
import 'package:coast_mfi/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:coast_mfi/features/member_entry/data/models/member_dropdowns.dart';
import 'package:coast_mfi/features/member_entry/domain/entities/member_entry_payload.dart';
import 'package:coast_mfi/features/member_entry/domain/entities/member_form.dart';
import 'package:coast_mfi/features/member_entry/domain/usecases/fetch_member_lookups_usecase.dart';
import 'package:coast_mfi/features/member_entry/domain/usecases/submit_member_usecase.dart';
import 'package:coast_mfi/features/member_entry/presentation/screens/member_entry_screen.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockAuth extends MockCubit<AuthState> implements AuthCubit {}

/// The member form opened from the Sync screen on a queued member.
void main() {
  late AppDatabase db;
  late int outboxId;
  late _MockAuth auth;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final submissions = SubmissionDao(db);
    final lookupDao = LookupDao(db);
    final workingDate = WorkingDateService(preferences);
    auth = _MockAuth();
    when(() => auth.officer).thenReturn(null);

    await getIt.reset();
    getIt
      ..registerSingleton<AuthCubit>(auth)
      ..registerSingleton<SyncDao>(SyncDao(db))
      ..registerSingleton<SubmissionDao>(submissions)
      ..registerSingleton<LookupDao>(lookupDao)
      ..registerSingleton<WorkingDateService>(workingDate)
      ..registerSingleton<SubmitMemberUsecase>(
        SubmitMemberUsecase(submissions, workingDate),
      )
      ..registerSingleton<FetchMemberLookupsUsecase>(
        FetchMemberLookupsUsecase(lookupDao),
      );

    await db
        .into(db.groups)
        .insert(GroupsCompanion.insert(id: const Value(7), registerId: 1, name: 'Branch'));

    final form = MemberFormValues(
      group: const GroupRow(id: 7, registerId: 1, name: 'Branch'),
      text: const {
        MemberTextField.memberName: 'Rahima Begum',
        MemberTextField.fatherName: 'Karim Mia',
        MemberTextField.motherName: 'Sahera Khatun',
        MemberTextField.contactNo: '01712345678',
      },
      maritalStatus: const MemberDropdownOption(
        value: 0,
        code: 'M',
        text: 'Married',
      ),
      gender: const MemberDropdownOption(
        value: 0,
        code: 'F',
        text: 'Female',
      ),
      dates: {MemberDateField.admissionDate: DateTime(2026, 8, 1)},
      lookups: const {
        MemberLookup.authorizedPerson: MemberDropdownOption(
          value: 9001,
          text: 'Officer One',
        ),
      },
    );
    outboxId = await submissions.enqueue(
      type: OutboxType.memberEntry,
      payload: MemberEntryPayload.fromForm(
        form,
        fallbackEmployeeId: 9001,
      ).toJson(),
      workingDate: DateTime(2026, 8, 1),
    );
  });

  tearDown(() async {
    await getIt.reset();
    await db.close();
  });

  Future<void> pumpScreen(
    WidgetTester tester, {
    double textScale = 1.0,
    Size size = const Size(400, 900),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    tester.view.padding = const FakeViewPadding(top: 30, bottom: 24);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      BlocProvider<AuthCubit>.value(
        value: auth,
        child: MaterialApp(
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
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: MemberEntryScreen(outboxId: outboxId),
        ),
      ),
    );
    // The queued row and the groups load from the in-memory database.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    '[TASK-003] T09 opens titled for editing, filled from the queue',
    (tester) async {
      await pumpScreen(tester);

      expect(find.text('Edit queued member'), findsOneWidget);
      // Step 1 is Photos; jump to Member to inspect the queued personal fields.
      await tester.tap(find.byIcon(Icons.badge_outlined));
      await tester.pumpAndSettle();

      expect(find.text('Rahima Begum'), findsOneWidget);
      // The queued group, not an empty picker.
      expect(find.text('Branch'), findsOneWidget);
    },
  );

  for (final scale in [1.0, 2.0]) {
    testWidgets(
      '[TASK-003] T10 offline, the queued lookup label survives, fits at ${scale}x',
      (tester) async {
        await pumpScreen(tester, textScale: scale, size: const Size(320, 900));

        await tester.tap(find.byIcon(Icons.badge_outlined));
        await tester.pumpAndSettle();

        // The lookup list never loaded, but the label the payload carried is
        // kept, so the officer still reads who the authorized person was.
        expect(find.text('Officer One'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'scrolling down and navigating to address or next resets scroll to top',
    (tester) async {
      await pumpScreen(tester, size: const Size(400, 600));

      final scrollableFinder = find.byType(SingleChildScrollView);
      expect(scrollableFinder, findsOneWidget);

      final scroll =
          tester.widget<SingleChildScrollView>(scrollableFinder).controller!;

      // Drag to scroll down on the member step
      await tester.drag(scrollableFinder, const Offset(0, -250));
      await tester.pumpAndSettle();

      expect(scroll.offset, greaterThan(0));

      // Tap Address tab directly
      await tester.tap(find.byIcon(Icons.home_outlined));
      await tester.pumpAndSettle();

      // Form on Address step must start from the top
      expect(scroll.offset, equals(0.0));
      expect(find.text('Present address'), findsOneWidget);

      // Drag to scroll down on Address step
      await tester.drag(scrollableFinder, const Offset(0, -100));
      await tester.pumpAndSettle();
      expect(scroll.offset, greaterThan(0));

      // Tap Back button in MemberNavBar
      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();

      // Returning to previous step must also start from the top
      expect(scroll.offset, equals(0.0));
    },
  );
}
