import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:coast_mfi/config/l10n/app_localizations.dart';
import 'package:coast_mfi/config/theme/app_theme.dart';
import 'package:coast_mfi/core/database/app_database.dart';
import 'package:coast_mfi/core/database/daos/lookup_dao.dart';
import 'package:coast_mfi/core/database/daos/submission_dao.dart';
import 'package:coast_mfi/core/database/daos/sync_dao.dart';
import 'package:coast_mfi/core/di/injection.dart';
import 'package:coast_mfi/core/services/working_date_service.dart';
import 'package:coast_mfi/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:coast_mfi/features/member_entry/domain/entities/member_form.dart';
import 'package:coast_mfi/features/member_entry/domain/entities/nid_ocr_data.dart';
import 'package:coast_mfi/features/member_entry/domain/services/nid_ocr_service.dart';
import 'package:coast_mfi/features/member_entry/domain/usecases/fetch_member_lookups_usecase.dart';
import 'package:coast_mfi/features/member_entry/domain/usecases/submit_member_usecase.dart';
import 'package:coast_mfi/features/member_entry/presentation/screens/member_entry_screen.dart';
import 'package:coast_mfi/features/member_entry/presentation/widgets/member_photo_slot.dart';
import 'package:coast_mfi/features/member_entry/presentation/widgets/member_photos_section.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockAuth extends MockCubit<AuthState> implements AuthCubit {}

class _FakeNidOcrService implements NidOcrService {
  NidOcrData nextResult = const NidOcrData(
    memberName: 'RAHIMA BEGUM',
    fatherName: 'KARIM MIA',
    motherName: 'SAHERA KHATUN',
    dateOfBirth: null,
    smartCard: '1234567890',
    nationalId: '19941234567890123',
  );

  int scanCalls = 0;

  @override
  Future<NidOcrData> scan({File? frontImage, File? backImage}) async {
    scanCalls++;
    return nextResult;
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  late AppDatabase db;
  late _MockAuth auth;
  late _FakeNidOcrService fakeOcr;
  late Directory tempDir;
  late File nidFrontFile;

  setUp(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/image_picker'),
          (call) async => nidFrontFile.path,
        );

    tempDir = await Directory.systemTemp.createTemp('nid_ocr_test_');
    nidFrontFile = File('${tempDir.path}/nid_front.jpg')
      ..writeAsBytesSync(const [0xFF, 0xD8, 0xFF, 0xD9]);

    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final submissions = SubmissionDao(db);
    final lookupDao = LookupDao(db);
    final workingDate = WorkingDateService(preferences);
    auth = _MockAuth();
    when(() => auth.officer).thenReturn(null);
    fakeOcr = _FakeNidOcrService()
      ..nextResult = NidOcrData(
        memberName: 'RAHIMA BEGUM',
        fatherName: 'KARIM MIA',
        motherName: 'SAHERA KHATUN',
        dateOfBirth: DateTime(1994, 2, 14),
        smartCard: '1234567890',
        nationalId: '19941234567890123',
      );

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
      )
      ..registerSingleton<NidOcrService>(fakeOcr);
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/image_picker'),
          null,
        );
    imageCache.clear();
    imageCache.clearLiveImages();
    await getIt.reset();
    await db.close();
    if (tempDir.existsSync()) {
      try {
        tempDir.deleteSync(recursive: true);
      } catch (_) {
        // Windows may briefly retain a handle on decoded preview files.
      }
    }
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 900);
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
          home: const MemberEntryScreen(),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'starts on Photos step, captures NID photo, runs OCR, auto-fills editable fields',
    (tester) async {
      await pumpScreen(tester);

      // Step 1 is Photos with the NID OCR hint banner and NID Front slot first.
      expect(find.byType(MemberPhotosSection), findsOneWidget);
      expect(find.byType(MemberPhotoSlot), findsNWidgets(4));
      expect(
        find.text(
          'Take or choose NID front and back photos to auto-fill member details, or continue to enter manually.',
        ),
        findsOneWidget,
      );

      // Tap "Take photo" on the first slot (NID front).
      await tester.tap(find.text('Take photo').first);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      expect(fakeOcr.scanCalls, 1);
      expect(
        find.text('NID details extracted. Review and edit in the next steps.'),
        findsOneWidget,
      );

      // Navigate to Member step and verify fields are auto-filled AND editable.
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('RAHIMA BEGUM'), findsOneWidget);
      expect(find.text('KARIM MIA'), findsOneWidget);
      expect(find.text('SAHERA KHATUN'), findsOneWidget);
      expect(find.text('14 Feb 1994'), findsOneWidget);

      // Officer edits the auto-filled Member name.
      await tester.enterText(
        find.widgetWithText(TextFormField, 'RAHIMA BEGUM'),
        'Rahima Khatun',
      );
      await tester.pump();
      expect(find.text('Rahima Khatun'), findsOneWidget);

      // Navigate to Contact step and verify NID / Smart Card are auto-filled & editable.
      await tester.tap(find.byIcon(Icons.contact_phone_outlined));
      await tester.pumpAndSettle();

      expect(find.text('19941234567890123'), findsOneWidget);
      expect(find.text('1234567890'), findsOneWidget);

      // Go back to Photos and capture NID back: manual edit to name is preserved.
      fakeOcr.nextResult = const NidOcrData(
        memberName: 'DIFFERENT NAME',
        smartCard: '0987654321',
      );
      await tester.tap(find.byIcon(Icons.photo_camera_outlined));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Take photo').at(1));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.badge_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Rahima Khatun'), findsOneWidget);
      expect(find.text('DIFFERENT NAME'), findsNothing);

      // Smart card (not manually edited) was updated by the second scan.
      await tester.tap(find.byIcon(Icons.contact_phone_outlined));
      await tester.pumpAndSettle();
      expect(find.text('0987654321'), findsOneWidget);
    },
  );

  testWidgets('shows Bangla OCR parent names as English in the textboxes', (
    tester,
  ) async {
    await pumpScreen(tester);

    fakeOcr.nextResult = const NidOcrData(
      memberName: 'RAHIMA BEGUM',
      fatherName: 'আব্দুল করিম',
      motherName: 'সাহেরা খাতুন',
    );

    await tester.tap(find.text('Take photo').first);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Abdul Karim'), findsOneWidget);
    expect(find.text('Sahera Khatun'), findsOneWidget);
    expect(find.text('আব্দুল করিম'), findsNothing);
    expect(find.text('সাহেরা খাতুন'), findsNothing);
  });

  testWidgets('MemberPhotosSection handles empty and failed OCR states cleanly', (
    tester,
  ) async {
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
        home: Scaffold(
          body: SingleChildScrollView(
            child: MemberPhotosSection(
              files: const {MemberFileField.nidFrontImg: '/tmp/nid.jpg'},
              onCapture: (_) {},
              onPickFile: (_) {},
              onClear: (_) {},
              nidScanStatus: NidScanStatus.empty,
              onRescanNid: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Could not read text from the NID photo. Try a clearer photo or enter manually.',
      ),
      findsOneWidget,
    );
    expect(find.text('Re-scan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
