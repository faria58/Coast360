import 'package:coast_mfi/config/l10n/app_localizations.dart';
import 'package:coast_mfi/config/theme/app_theme.dart';
import 'package:coast_mfi/core/database/app_database.dart';
import 'package:coast_mfi/core/database/tables/outbox_tables.dart';
import 'package:coast_mfi/features/collection/presentation/cubit/collection_sheet_cubit.dart';
import 'package:coast_mfi/features/collection/presentation/widgets/member_collection_detail_sheet.dart';
import 'package:coast_mfi/features/collection/presentation/widgets/member_collection_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

/// One member on the group list.
///
/// The row is read-only: an amount is only ever entered on the member's form,
/// and nothing reaches the outbox until that form is saved. These pin down
/// what decides what is recorded — not the styling.
void main() {
  MemberRow member({double? compulsory = 217, double? voluntary = 20}) =>
      MemberRow(
        id: 514,
        groupId: 24,
        registerId: 1,
        code: '0312514',
        name: 'Rina Akter',
        compulsorySummaryId: 343,
        compulsoryAmount: compulsory,
        voluntarySummaryId: 344,
        voluntaryAmount: voluntary,
      );

  MemberLoanRow loan({int summaryId = 13, double due = 500}) => MemberLoanRow(
    summaryId: summaryId,
    memberId: 514,
    loanComponentId: 3,
    component: 'G - 282.1 - Agrosor',
    due: due,
  );

  Future<List<RowEntry>> pumpRow(
    WidgetTester tester,
    SheetMember entry, {
    double textScale = 1.0,
    Size size = const Size(400, 1000),
  }) async {
    final committed = <RowEntry>[];

    tester.view.physicalSize = size;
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
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: Column(
            children: [
              MemberCollectionRow(entry: entry, onCommit: committed.add),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return committed;
  }

  group('[TASK-001] T15 read-only row', () {
    testWidgets('has no input and shows the amount owed', (tester) async {
      await pumpRow(tester, SheetMember(member: member(), loans: [loan()]));

      expect(find.byType(TextField), findsNothing);
      // The loan due only: 217 / 20 are savings balances, not money owed.
      expect(find.text('৳ 500.00'), findsOneWidget);
    });

    testWidgets('tapping the row opens the member form', (tester) async {
      await pumpRow(tester, SheetMember(member: member(), loans: [loan()]));

      await tester.tap(find.text('Rina Akter'));
      await tester.pumpAndSettle();

      expect(find.byType(MemberCollectionDetailSheet), findsOneWidget);
      expect(find.text('Cash in'), findsOneWidget);
    });

    testWidgets('saving the form commits what it holds', (tester) async {
      final committed = await pumpRow(
        tester,
        SheetMember(member: member(), loans: [loan()]),
      );

      await tester.tap(find.text('Rina Akter'));
      await tester.pumpAndSettle();

      // The officer took 213 against the loan, not the full 500.
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('coll-loan-13')),
          matching: find.byType(TextField),
        ),
        '213',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(committed, hasLength(1));
      // Savings start blank — nothing is taken from them unless typed.
      expect(committed.single.compulsory, 0);
      expect(committed.single.voluntary, 0);
      expect(committed.single.loans[13], 213);
      expect(committed.single.total, 213);
      expect(find.byType(MemberCollectionDetailSheet), findsNothing);
    });

    testWidgets('dismissing the form commits nothing', (tester) async {
      final committed = await pumpRow(
        tester,
        SheetMember(member: member(), loans: [loan()]),
      );

      await tester.tap(find.text('Rina Akter'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(committed, isEmpty);
    });
  });

  CollectionRow taken() => CollectionRow(
    id: 1,
    memberId: 514,
    groupId: 24,
    registerId: 1,
    officeId: 93,
    workingDate: DateTime(2026, 8, 3),
    compulsorySaving: 217,
    voluntarySaving: 0,
    loanAmount: 500,
    termSavingAmount: 0,
    compulsorySavingRefund: 0,
    voluntarySavingRefund: 0,
    totalAmount: 717,
    createdAt: DateTime(2026, 8, 3),
  );

  group('a collected member shows what was taken and where it is', () {
    // Only work still on the device reaches the row as collected; an uploaded
    // collection is dropped by the cubit (collection_sheet_refresh_test).
    for (final (status, label, icon) in [
      (OutboxStatus.pending, 'Queued', Icons.check_circle_outline),
      (OutboxStatus.inFlight, 'Sending…', Icons.cloud_upload_outlined),
      (OutboxStatus.failed, 'Failed', Icons.error_outline),
    ]) {
      testWidgets('${status.name}: $label', (tester) async {
        await pumpRow(
          tester,
          SheetMember(
            member: member(),
            loans: [loan()],
            collection: taken(),
            uploadStatus: status,
          ),
        );

        expect(find.text('৳ 717.00'), findsOneWidget);
        expect(find.text(label), findsOneWidget);
        expect(find.byIcon(icon), findsOneWidget);
      });
    }
  });

  group('layout', () {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('fits at ${scale}x font scale', (tester) async {
        await pumpRow(
          tester,
          SheetMember(member: member(), loans: [loan(), loan(summaryId: 14)]),
          textScale: scale,
          size: const Size(320, 900),
        );
        expect(tester.takeException(), isNull);
      });
    }
  });
}
