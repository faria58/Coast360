import 'dart:convert';

import '../../../../core/database/app_database.dart';
import 'collection_payload.dart';

/// The most an officer may hand back in one visit, across both savings.
///
/// Combined, not per saving: 500 + 500 is allowed, 500 + 600 is not. Each
/// refund is separately bounded by the balance it comes out of.
const double kMaxCombinedRefund = 1000;

/// What the officer has entered for one member, ready to save.
///
/// The shape a collection takes as it crosses from the UI into the outbox. The
/// form builds it; the cubit turns it into a payload.
class RowEntry {
  const RowEntry({
    required this.compulsory,
    required this.voluntary,
    required this.loans,
    this.rebates = const {},
    this.compulsoryRefund = 0,
    this.voluntaryRefund = 0,
    this.dps = const [],
  });

  final double compulsory;
  final double voluntary;

  /// Loan collection amounts, keyed by `loanSummaryId`.
  final Map<int, double> loans;

  /// Loan rebate amounts, keyed by `loanSummaryId`. A loan rebated today is
  /// here and not in [loans] — the two are alternatives, never summed.
  final Map<int, double> rebates;

  /// Money handed back to the member out of this visit's cash.
  final double compulsoryRefund;
  final double voluntaryRefund;

  /// DPS contributions. Empty unless the member holds a DPS.
  final List<DpsEntry> dps;

  double get refundTotal => compulsoryRefund + voluntaryRefund;

  /// Cash in: everything taken this visit, rebates included.
  double get total =>
      compulsory +
      voluntary +
      loans.values.fold<double>(0, (sum, v) => sum + v) +
      rebates.values.fold<double>(0, (sum, v) => sum + v) +
      dps.fold<double>(0, (sum, d) => sum + d.collectionAmount);
}

/// One DPS contribution, keyed by the term-saving summary id.
class DpsEntry {
  const DpsEntry({required this.summaryId, required this.collectionAmount});

  final int summaryId;
  final double collectionAmount;
}

/// Turns what the officer entered into the request that is queued.
///
/// The one mapping from form to payload, shared by the Collection tab and the
/// Sync screen's edit so the two can never queue different shapes for the
/// same entry. Zero lines are dropped rather than posted — an untouched
/// component is not a payment of nothing against it.
CollectionPayload buildCollectionPayload({
  required RowEntry row,
  required int officeId,
  required int groupId,
  required int memberId,
  required DateTime transactionDate,
  int? compulsorySummaryId,
  int? voluntarySummaryId,
  String collectionType = 'R',
}) => CollectionPayload(
  officeId: officeId,
  groupId: groupId,
  memberId: memberId,
  transactionDate: transactionDate,
  collectionType: collectionType,
  compulsorySavingSummaryId: compulsorySummaryId,
  compulsorySavingCollectionAmount: row.compulsory,
  compulsorySavingRefund: row.compulsoryRefund,
  volunteerSavingSummaryId: voluntarySummaryId,
  volunteerSavingCollectionAmount: row.voluntary,
  volunteerSavingRefund: row.voluntaryRefund,
  loans: [
    for (final id in {...row.loans.keys, ...row.rebates.keys})
      if ((row.loans[id] ?? 0) > 0 || (row.rebates[id] ?? 0) > 0)
        LoanCollection(
          loanSummaryId: id,
          collectionAmount: row.loans[id] ?? 0,
          rebateAmount: row.rebates[id] ?? 0,
        ),
  ],
  dps: [
    for (final d in row.dps)
      if (d.collectionAmount > 0)
        TermCollection(
          summaryId: d.summaryId,
          collectionAmount: d.collectionAmount,
          kind: TermKind.dps,
        ),
  ],
);

/// A rule the entered figures break. The domain reports *which*; the sheet
/// turns it into localised text.
enum CollectionRule {
  compulsoryRefundOverBalance,
  voluntaryRefundOverBalance,
  refundTotalTooLarge,

  /// Nothing taken and nothing handed back — not a visit worth recording.
  nothingToSave,
}

/// One collectable loan on the form.
class LoanLine {
  LoanLine._({
    required this.summaryId,
    required this.component,
    required this.due,
    required this.target,
    required this.realizableAmount,
    required this.collection,
    required this.rebate,
  });

  final int summaryId;
  final String component;
  final double due;

  /// Null for 95% of loans in the live data.
  final double? target;

  /// Null for 82% of loans in the live data.
  final double? realizableAmount;

  double collection;
  double rebate;

  /// When true the loan counts its [rebate] and its [collection] is ignored.
  bool rebateChecked = false;

  /// What this loan adds to cash in.
  double get amount => rebateChecked ? rebate : collection;
}

/// A loan the member has overpaid. Shown, never collectable.
class LoanCredit {
  const LoanCredit({required this.component, required this.credit});

  final String component;

  /// Negative: the amount the member holds in credit.
  final double credit;
}

/// One DPS the member holds, with what the officer is collecting into it.
class DpsLine {
  DpsLine._(this.holding, this.collection);

  final DpsHolding holding;
  double collection;

  int get summaryId => holding.summaryId;
}

/// The per-member collection form: what is seeded, what the officer has
/// entered, and the rules those figures must meet.
///
/// Pure Dart so every rule is tested without pumping a widget. The detail
/// sheet renders this and forwards each edit to it; it decides nothing itself.
class MemberCollectionForm {
  MemberCollectionForm._({
    required this.compulsoryBalance,
    required this.voluntaryBalance,
    required this.compulsory,
    required this.voluntary,
    required this.compulsoryRefund,
    required this.voluntaryRefund,
    required this.loans,
    required this.credits,
    required this.dps,
  });

  /// Seeds the form from the member's synced data, or from today's saved
  /// collection when they have already been visited.
  ///
  /// Savings start blank: `compulsoryAmount` / `voluntaryAmount` are the
  /// member's **balances** (median 7,300 in the live export), not an amount
  /// owed, so seeding a collection from them would pre-fill the whole balance
  /// as cash in.
  ///
  /// The saved record keeps one loan total, not a per-loan split, so loans
  /// re-seed from their target — unless [queued] is given.
  ///
  /// [queued] is the request still waiting in the upload queue (the Sync
  /// screen's edit). It *does* keep the per-loan split, rebates and each DPS,
  /// so when present every entered figure comes from it, and only the
  /// display figures (balance, due, target) come from the synced data.
  factory MemberCollectionForm.seed({
    required MemberRow member,
    required List<MemberLoanRow> loans,
    List<TermSavingRow> termSavings = const [],
    CollectionRow? collection,
    CollectionPayload? queued,
  }) {
    final holdings = dpsHoldings(termSavings);
    final savedTerm = collection?.termSavingAmount ?? 0;

    final form = MemberCollectionForm._(
      compulsoryBalance: member.compulsoryAmount ?? 0,
      voluntaryBalance: member.voluntaryAmount ?? 0,
      compulsory: _whole(collection?.compulsorySaving),
      voluntary: _whole(collection?.voluntarySaving),
      compulsoryRefund: _whole(collection?.compulsorySavingRefund),
      voluntaryRefund: _whole(collection?.voluntarySavingRefund),
      loans: [
        for (final loan in loans)
          LoanLine._(
            summaryId: loan.summaryId,
            component: loan.component,
            due: loan.due,
            target: loan.target,
            realizableAmount: loan.realizableAmount,
            // The collection box starts blank so the officer can input whatever
            // value they want, rather than pre-filling with target.
            collection: 0,
            rebate: _whole(loan.realizableAmount),
          ),
      ],
      credits: const [],
      dps: [
        for (final h in holdings)
          DpsLine._(
            h,
            // The collection box starts blank unless re-editing today's saved visit.
            _whole(
              holdings.length == 1 && savedTerm > 0 ? savedTerm : 0,
            ),
          ),
      ],
    );
    if (queued != null) form._applyQueued(queued);
    return form;
  }

  void _applyQueued(CollectionPayload queued) {
    compulsory = queued.compulsorySavingCollectionAmount;
    voluntary = queued.volunteerSavingCollectionAmount;
    compulsoryRefund = queued.compulsorySavingRefund;
    voluntaryRefund = queued.volunteerSavingRefund;

    for (final line in loans) {
      final sent = queued.loans
          .where((l) => l.loanSummaryId == line.summaryId)
          .firstOrNull;
      if (sent == null) {
        // Zero lines are dropped when a collection is saved, so a loan the
        // queue does not mention was not collected on that visit.
        line.collection = 0;
      } else if (sent.rebateAmount > 0) {
        // Rebated: the collection box keeps its target seed, so unticking
        // Rebate brings back a sensible figure rather than zero.
        line
          ..rebateChecked = true
          ..rebate = sent.rebateAmount;
      } else {
        line.collection = sent.collectionAmount;
      }
    }

    for (final line in dps) {
      line.collection =
          queued.dps
              .where((d) => d.summaryId == line.summaryId)
              .firstOrNull
              ?.collectionAmount ??
          0;
    }
  }

  final double compulsoryBalance;
  final double voluntaryBalance;

  double compulsory;
  double voluntary;
  double compulsoryRefund;
  double voluntaryRefund;

  final List<LoanLine> loans;
  final List<LoanCredit> credits;

  final List<DpsLine> dps;

  DpsLine dpsLine(int summaryId) =>
      dps.firstWhere((d) => d.summaryId == summaryId);

  LoanLine loan(int summaryId) =>
      loans.firstWhere((l) => l.summaryId == summaryId);

  // --- Totals -------------------------------------------------------------

  /// Compulsory + voluntary + each loan's collection or rebate + DPS.
  double get cashIn =>
      compulsory +
      voluntary +
      loans.fold<double>(0, (sum, l) => sum + l.amount) +
      dps.fold<double>(0, (sum, d) => sum + d.collection);

  /// Compulsory refund + voluntary refund. Never clamped: a figure over a limit
  /// is reported by [violations], not quietly reduced.
  double get cashOut => compulsoryRefund + voluntaryRefund;

  // --- Rules --------------------------------------------------------------

  /// Every rule currently broken, most specific first.
  List<CollectionRule> get violations => [
    if (compulsoryRefund > compulsoryBalance + _epsilon)
      CollectionRule.compulsoryRefundOverBalance,
    if (voluntaryRefund > voluntaryBalance + _epsilon)
      CollectionRule.voluntaryRefundOverBalance,
    if (cashOut > kMaxCombinedRefund + _epsilon)
      CollectionRule.refundTotalTooLarge,
    if (cashIn <= _epsilon && cashOut <= _epsilon) CollectionRule.nothingToSave,
  ];

  bool get canSave => violations.isEmpty;

  /// Builds what is saved. Only meaningful when [canSave].
  RowEntry toRowEntry() => RowEntry(
    compulsory: compulsory,
    voluntary: voluntary,
    compulsoryRefund: compulsoryRefund,
    voluntaryRefund: voluntaryRefund,
    loans: {
      for (final l in loans)
        if (!l.rebateChecked) l.summaryId: l.collection,
    },
    rebates: {
      for (final l in loans)
        if (l.rebateChecked) l.summaryId: l.rebate,
    },
    dps: [
      for (final d in dps)
        DpsEntry(summaryId: d.summaryId, collectionAmount: d.collection),
    ],
  );

  /// Collections are whole taka — the server stores them as integers (a
  /// `1000.0` was refused on 06 Oct 2026). Seeds from figures that carry paisa
  /// (a target, a realizable amount) are rounded, so what the form shows is
  /// exactly what is sent.
  static double _whole(double? amount) => (amount ?? 0).roundToDouble();

  /// Money is compared to the cent; anything finer is float noise.
  static const _epsilon = 0.005;
}

/// A DPS the member holds, read from one `termSavings[]` item.
///
/// The vendor's spec gives the item as `{summaryId, accountNo, Target,
/// Amount}` — `Amount` being the saved balance. The live server has never sent
/// one, so names are matched case-insensitively and numbers leniently, the way
/// the rest of the export has had to be read.
class DpsHolding {
  const DpsHolding({
    required this.summaryId,
    this.accountNo,
    this.target,
    this.balance,
  });

  final int summaryId;
  final String? accountNo;

  /// The instalment the member is expected to pay. Null when not sent.
  final double? target;

  /// What is saved so far (`Amount`).
  final double? balance;

  /// Parses one stored `termSavings` item. Null when it is not a DPS this
  /// screen can collect into: unreadable, no summary id, or marked as an FDR.
  ///
  /// The spec carries no DPS/FDR discriminator, so an item is treated as a DPS
  /// unless something in it says FDR — the question is open with the vendor.
  static DpsHolding? fromRaw(String raw) {
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return null;
    }
    if (decoded is! Map) return null;

    final fields = {
      for (final e in decoded.entries) e.key.toString().toLowerCase(): e.value,
    };
    Object? field(List<String> names) {
      for (final n in names) {
        if (fields.containsKey(n)) return fields[n];
      }
      return null;
    }

    final looksFdr = fields.values.any(
      (v) => v is String && v.toLowerCase().contains('fdr'),
    );
    if (looksFdr) return null;

    final summaryId = _lenientNumber(
      field(['summaryid', 'dpssummaryid', 'termsavingsummaryid']),
    )?.toInt();
    if (summaryId == null || summaryId <= 0) return null;

    return DpsHolding(
      summaryId: summaryId,
      accountNo: field(['accountno'])?.toString(),
      target: _lenientNumber(field(['target', 'dpstarget'])),
      balance: _lenientNumber(field(['amount', 'balance'])),
    );
  }
}

/// Every collectable DPS in a member's stored `termSavings`.
List<DpsHolding> dpsHoldings(List<TermSavingRow> rows) {
  final seen = <int>{};
  final holdings = <DpsHolding>[];
  for (final row in rows) {
    final holding = DpsHolding.fromRaw(row.rawJson);
    if (holding != null && seen.add(holding.summaryId)) {
      holdings.add(holding);
    }
  }
  return holdings;
}

/// The server sends numbers as numbers or as quoted strings, field by field.
double? _lenientNumber(Object? value) => switch (value) {
  final num n => n.toDouble(),
  final String s => double.tryParse(s.trim()),
  _ => null,
};
