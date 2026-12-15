import 'package:coast_mfi/config/l10n/app_localizations.dart';
import 'package:coast_mfi/config/theme/app_theme.dart';
import 'package:coast_mfi/core/database/app_database.dart';
import 'package:coast_mfi/features/collection/presentation/cubit/collection_sheet_cubit.dart';
import 'package:coast_mfi/features/collection/presentation/widgets/member_collection_detail_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

/// The member collection form as an officer sees it. The rules themselves are
/// pinned in `member_collection_form_test.dart`; these check that the sheet
/// shows them — the rebate swap, the blocked Save, and a layout that survives
/// a large font scale.
void main() {
  const member = MemberRow(
    id: 514,
    groupId: 24,
    registerId: 1,
    code: '0312514',
    name: 'Rina Akter',
    compulsorySummaryId: 343,
    compulsoryAmount: 1000,
    voluntarySummaryId: 344,
    voluntaryAmount: 1000,
  );

  MemberLoanRow loan({
    int summaryId = 13,
    double? target,
    double? realizable,
  }) => MemberLoanRow(
    summaryId: summaryId,
    memberId: 514,
    loanComponentId: 3,
    component: 'G - 282.1 - Agrosor-TI46I7D',
    due: 6694.87,
    target: target,
    realizableAmount: realizable,
  );

  const dps = TermSavingRow(
    id: 1,
    memberId: 514,
    rawJson:
        '{"summaryId":901,"accountNo":"TS-0042","Target":500,"Amount":2000}',
  );

  Future<void> pumpSheet(
    WidgetTester tester,
    SheetMember entry, {
    double textScale = 1.0,
    Size size = const Size(400, 1400),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    // Real device insets: a status bar and a gesture bar. Without them a
    // layout can pass here and overflow on a handset.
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
        home: Scaffold(body: MemberCollectionDetailSheet(entry: entry)),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder field(String key) => find.descendant(
    of: find.byKey(ValueKey(key)),
    matching: find.byType(TextField),
  );

  Finder cashIn(String amount) => find.descendant(
    of: find.byKey(const ValueKey('cash-in')),
    matching: find.text(amount),
  );

  FilledButton saveButton(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byType(FilledButton));

  testWidgets(
    '[TASK-001] T12 ticking Rebate swaps the collection box for a rebate box',
    (tester) async {
      await pumpSheet(
        tester,
        SheetMember(
          member: member,
          loans: [loan(target: 500, realizable: 300)],
        ),
      );

      // Savings and loan collection start blank.
      expect(cashIn('৳ 0.00'), findsOneWidget);
      expect(
        tester.widget<TextField>(field('coll-loan-13')).controller!.text,
        '',
      );
      expect(field('coll-loan-13'), findsOneWidget);
      expect(field('rebate-loan-13'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('rebate-check-13')));
      await tester.pumpAndSettle();

      expect(field('coll-loan-13'), findsNothing);
      expect(field('rebate-loan-13'), findsOneWidget);
      expect(
        tester.widget<TextField>(field('rebate-loan-13')).controller!.text,
        '300',
      );
      // The loan now contributes its rebate, not its due.
      expect(cashIn('৳ 300.00'), findsOneWidget);
    },
  );

  testWidgets('[TASK-001] T13 refunds of 500 + 600 block Save and say why', (
    tester,
  ) async {
    await pumpSheet(tester, const SheetMember(member: member, loans: []));

    await tester.enterText(field('refund-compulsory'), '500');
    await tester.enterText(field('refund-voluntary'), '600');
    await tester.pumpAndSettle();

    expect(saveButton(tester).onPressed, isNull);
    expect(find.text('Total refund cannot exceed 1,000.00.'), findsOneWidget);

    await tester.enterText(field('refund-compulsory'), '400');
    await tester.pumpAndSettle();

    expect(saveButton(tester).onPressed, isNotNull);
    expect(find.text('Total refund cannot exceed 1,000.00.'), findsNothing);
  });

  group('layout', () {
    // Officers run large font scales and Bangla is wordier. This has broken
    // three times elsewhere in the app.
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('[TASK-001] T14 fits at ${scale}x on a 320px handset', (
        tester,
      ) async {
        await pumpSheet(
          tester,
          SheetMember(
            member: member,
            loans: [loan(), loan(summaryId: 14, realizable: 7688.92)],
            termSavings: const [dps],
          ),
          textScale: scale,
          size: const Size(320, 1800),
        );
        expect(tester.takeException(), isNull);

        await tester.tap(find.byKey(const ValueKey('rebate-check-14')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });

  testWidgets('a loan with no target opens blank, its due shown beside it', (
    tester,
  ) async {
    await pumpSheet(tester, SheetMember(member: member, loans: [loan()]));

    expect(
      tester.widget<TextField>(field('coll-loan-13')).controller!.text,
      '',
    );
    expect(find.text('৳ 6,694.87'), findsOneWidget);
    expect(cashIn('৳ 0.00'), findsOneWidget);
  });
}
