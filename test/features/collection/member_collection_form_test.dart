import 'dart:convert';
import 'dart:io';

import 'package:coast_mfi/core/database/app_database.dart';
import 'package:coast_mfi/features/collection/domain/entities/member_collection_form.dart';
import 'package:flutter_test/flutter_test.dart';

/// The collection form's rules, without a widget in sight.
///
/// These figures become cash an officer takes or hands back, so each rule here
/// is the difference between a register that reconciles and one that does not.
void main() {
  MemberRow member({double? compulsory = 1000, double? voluntary = 1000}) =>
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

  MemberLoanRow loan({
    int summaryId = 13,
    double due = 500,
    double? target,
    double? realizable,
  }) => MemberLoanRow(
    summaryId: summaryId,
    memberId: 514,
    loanComponentId: 3,
    component: 'G - 282.1 - Agrosor',
    due: due,
    target: target,
    realizableAmount: realizable,
  );

  const dpsRow = TermSavingRow(
    id: 1,
    memberId: 514,
    // The vendor spec's termSavings item, stored as SyncDao stores it.
    rawJson:
        '{"summaryId":901,"accountNo":"TS-0042","Target":500,"Amount":2000}',
  );

  MemberCollectionForm seed({
    MemberRow? m,
    List<MemberLoanRow> loans = const [],
    List<TermSavingRow> terms = const [],
  }) => MemberCollectionForm.seed(
    member: m ?? member(),
    loans: loans,
    termSavings: terms,
  );

  group('cash in', () {
    test('[TASK-001] T01 sums savings, loan and DPS collections', () {
      final form = seed(loans: [loan()], terms: [dpsRow])
        ..compulsory = 200
        ..voluntary = 50;
      form.loan(13).collection = 500;
      form.dpsLine(901).collection = 100;

      expect(form.cashIn, 850);
    });

    test(
      '[TASK-001] T02 a rebated loan counts its rebate, not its collection',
      () {
        final form = seed(loans: [loan()])
          ..compulsory = 0
          ..voluntary = 0;
        form.loan(13)
          ..collection = 500
          ..rebateChecked = true
          ..rebate = 300;

        expect(form.cashIn, 300);

        // Unchecking brings the collection back untouched.
        form.loan(13).rebateChecked = false;
        expect(form.cashIn, 500);
      },
    );
  });

  group('refunds', () {
    test('[TASK-001] T03 500 + 500 is allowed and is the cash out', () {
      final form = seed()
        ..compulsoryRefund = 500
        ..voluntaryRefund = 500;

      expect(form.violations, isEmpty);
      expect(form.canSave, isTrue);
      expect(form.cashOut, 1000);
    });

    test('[TASK-001] T04 500 + 600 breaks the combined 1,000 limit', () {
      final form = seed()
        ..compulsoryRefund = 500
        ..voluntaryRefund = 600;

      expect(form.violations, [CollectionRule.refundTotalTooLarge]);
      expect(form.canSave, isFalse);
      // Reported, never quietly clamped.
      expect(form.cashOut, 1100);
    });

    test('400 + 600 is allowed again', () {
      final form = seed()
        ..compulsoryRefund = 400
        ..voluntaryRefund = 600;

      expect(form.canSave, isTrue);
    });

    test('[TASK-001] T05 a refund cannot exceed its own balance', () {
      final form = seed(m: member(compulsory: 300))..compulsoryRefund = 400;

      expect(
        form.violations,
        contains(CollectionRule.compulsoryRefundOverBalance),
      );
      expect(form.canSave, isFalse);
    });

    test('a member with no saving balance cannot be refunded from it', () {
      final form = seed(m: member(voluntary: null))..voluntaryRefund = 10;

      expect(
        form.violations,
        contains(CollectionRule.voluntaryRefundOverBalance),
      );
    });
  });

  group('seeding', () {
    test('[TASK-001] T06 loan collection starts blank, not prefilled with target', () {
      final form = seed(
        loans: [
          loan(summaryId: 1, due: 500),
          loan(summaryId: 2, due: 500, target: 400),
        ],
      );

      // The collection box starts blank so the officer can input whatever
      // value they want, rather than pre-filling with target.
      expect(form.loan(1).collection, 0);
      expect(form.loan(1).due, 500);
      expect(form.loan(2).collection, 0);
      expect(form.loan(2).target, 400);
    });

    test('[TASK-001] T07 rebate seeds from realizable amount, else blank', () {
      final form = seed(
        loans: [loan(summaryId: 1), loan(summaryId: 2, realizable: 7688.92)],
      );

      expect(form.loan(1).rebate, 0);
      // Rounded to whole taka — the server stores collections as integers.
      expect(form.loan(2).rebate, 7689);
    });

    test('a loan with negative due is included as a line for collection', () {
      final form = seed(loans: [loan(due: -2000)]);

      expect(form.loans, hasLength(1));
      expect(form.loans.single.due, -2000);
      expect(form.loans.single.collection, 0);
    });

    test('savings start blank — their figure is a balance, not a due', () {
      // compulsoryAmount has a median of 7,300 in the live export. Seeding a
      // collection from it would pre-fill the whole balance as cash in.
      final form = seed(m: member(compulsory: 7300, voluntary: 500));

      expect(form.compulsory, 0);
      expect(form.voluntary, 0);
      expect(form.compulsoryBalance, 7300);
      expect(form.cashIn, 0);
    });

    test('DPS holds its target, but collection box starts blank', () {
      final form = seed(terms: [dpsRow]);

      expect(form.dps.single.summaryId, 901);
      expect(form.dps.single.holding.balance, 2000);
      expect(form.dps.single.holding.accountNo, 'TS-0042');
      expect(form.dps.single.holding.target, 500);
      expect(form.dps.single.collection, 0);
    });

    test('every DPS a member holds gets its own line', () {
      final form = seed(
        terms: [
          dpsRow,
          const TermSavingRow(
            id: 2,
            memberId: 514,
            rawJson: '{"summaryId":"902","Target":"250.50"}',
          ),
        ],
      );

      expect(form.dps.map((d) => d.summaryId), [901, 902]);
      // Quoted numbers are read leniently, like the rest of the export.
      expect(form.dpsLine(902).collection, 0);
      expect(form.dpsLine(902).holding.target, 250.50);
    });

    test('duplicate DPS holdings with the same summaryId are deduplicated', () {
      final form = seed(terms: [dpsRow, dpsRow]);
      expect(form.dps, hasLength(1));
      expect(form.dps.single.summaryId, 901);
    });

    test('an item marked FDR, or unreadable, is not a DPS line', () {
      final form = seed(
        terms: const [
          TermSavingRow(
            id: 2,
            memberId: 514,
            rawJson: '{"summaryId":903,"accountNo":"FDR-7","Target":0}',
          ),
          // What SyncDao used to store: Map.toString(), which is not JSON.
          TermSavingRow(
            id: 3,
            memberId: 514,
            rawJson: '{summaryId: 904, Target: 500}',
          ),
          TermSavingRow(id: 4, memberId: 514, rawJson: '{"accountNo":"x"}'),
        ],
      );

      expect(form.dps, isEmpty);
    });

    test('a DPS without a target seeds blank', () {
      final form = seed(
        terms: const [
          TermSavingRow(id: 5, memberId: 514, rawJson: '{"summaryId":905}'),
        ],
      );

      expect(form.dps.single.holding.target, isNull);
      expect(form.dps.single.collection, 0);
    });

    test('an already-collected member re-seeds from what was saved', () {
      final form = MemberCollectionForm.seed(
        member: member(),
        loans: [loan(target: 450)],
        collection: CollectionRow(
          id: 1,
          memberId: 514,
          groupId: 24,
          registerId: 1,
          officeId: 93,
          workingDate: DateTime(2026, 8, 3),
          compulsorySaving: 150,
          voluntarySaving: 0,
          loanAmount: 500,
          termSavingAmount: 0,
          compulsorySavingRefund: 200,
          voluntarySavingRefund: 0,
          totalAmount: 650,
          createdAt: DateTime(2026, 8, 3),
        ),
      );

      expect(form.compulsory, 150);
      expect(form.voluntary, 0);
      expect(form.compulsoryRefund, 200);
      // The record keeps no per-loan split, so loans start blank unless queued.
      expect(form.loan(13).collection, 0);
    });

    test('real captured loans seed cleanly despite the missing fields', () {
      // `target` is null for 95% of live loans and `realizableAmount` for 82%.
      // Every one must still seed a usable collection figure.
      final json =
          jsonDecode(
                File('test/fixtures/export_register_1.json').readAsStringSync(),
              )
              as Map<String, dynamic>;
      final rows = <MemberLoanRow>[];
      void walk(Object? node) {
        if (node is Map<String, dynamic>) {
          if (node.containsKey('summaryId') && node.containsKey('due')) {
            rows.add(
              MemberLoanRow(
                summaryId: (node['summaryId'] as num).toInt(),
                memberId: 1,
                loanComponentId: 0,
                component: '',
                due: (node['due'] as num).toDouble(),
                target: (node['target'] as num?)?.toDouble(),
                realizableAmount: (node['realizableAmount'] as num?)
                    ?.toDouble(),
              ),
            );
          }
          node.values.forEach(walk);
        } else if (node is List) {
          node.forEach(walk);
        }
      }

      walk(json);
      expect(rows, isNotEmpty);

      final form = seed(loans: rows);
      for (final line in form.loans) {
        expect(line.collection, 0);
        expect(line.rebate, (line.realizableAmount ?? 0).roundToDouble());
      }
    });
  });

  group('rules that are gone', () {
    test('[TASK-001] T08 DPS may be collected below its target', () {
      final form = seed(terms: [dpsRow]);
      form.dpsLine(901).collection = 200;

      expect(form.canSave, isTrue);
    });

    test('nothing taken and nothing handed back is not a visit', () {
      // Savings start blank, so a member with no loans opens with nothing.
      final form = seed();

      expect(form.violations, [CollectionRule.nothingToSave]);
    });
  });

  group('what is saved', () {
    test('[TASK-001] T09 a rebated loan goes to rebates, not loans', () {
      final form = seed(
        loans: [
          loan(summaryId: 1, target: 500),
          loan(summaryId: 2, target: 500),
        ],
      );
      form.loan(1)
        ..rebateChecked = true
        ..rebate = 300;
      form.loan(2).collection = 500;

      final row = form.toRowEntry();

      expect(row.rebates, {1: 300});
      expect(row.loans.containsKey(1), isFalse);
      expect(row.loans[2], 500);
      // Savings start blank: 500 collected plus 300 rebated.
      expect(row.total, form.cashIn);
      expect(row.total, 800);
    });
  });
}
