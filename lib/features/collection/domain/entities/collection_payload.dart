import 'package:equatable/equatable.dart';

import '../../../../core/utils/app_date.dart';

/// One recorded collection, in the shape the server is expected to want.
///
/// **This contract is only partly verified.** The field names and the
/// `sourceBy: "M"` convention are transcribed from the written spec. The first
/// real POST (06 Oct 2026) proved the date must be ISO 8601, not the spec's
/// `MM/dd/yyyy`; the rest has not yet been accepted by the server.
///
/// It is deliberately confined to this one class and its [toJson]. When the
/// vendor supplies the real route, the change is here and in the upload
/// adapter — not scattered through the collection screens.
class CollectionPayload extends Equatable {
  const CollectionPayload({
    required this.officeId,
    required this.groupId,
    required this.memberId,
    required this.transactionDate,
    this.collectionType = 'R',
    this.compulsorySavingSummaryId,
    this.compulsorySavingCollectionAmount = 0,
    this.compulsorySavingRefund = 0,
    this.volunteerSavingSummaryId,
    this.volunteerSavingCollectionAmount = 0,
    this.volunteerSavingRefund = 0,
    this.loans = const [],
    this.dps = const [],
    this.fdr = const [],
  });

  /// Reads back a queued payload — the inverse of [toJson].
  ///
  /// The one decoder for a queued collection, used both by the upload and by
  /// the Sync screen's edit, so the two can never read it differently (the
  /// upload's own decoder once dropped `dps` and `fdr`). Lenient: numbers may
  /// come back as `int`, `double` or text, and a missing list is empty.
  ///
  /// [transactionDate] is the outbox row's stored working date, not a re-parse
  /// of the formatted string, so a queued entry cannot drift if the request
  /// date format ever changes.
  factory CollectionPayload.fromJson(
      Map<String, dynamic> json, {
        required DateTime transactionDate,
      }) {
    List<Map<String, dynamic>> list(List<String> keys) {
      // The loans list was renamed on the wire from `loan` to `loans`. Queued
      // entries saved before that still carry the old key, so read either.
      for (final key in keys) {
        final value = json[key];
        if (value is List) {
          return [
            for (final item in value)
              if (item is Map<String, dynamic>) item,
          ];
        }
      }
      return const [];
    }

    return CollectionPayload(
      officeId: _int(json['officeId']) ?? 0,
      groupId: _int(json['groupId']) ?? 0,
      memberId: _int(json['memberId']) ?? 0,
      transactionDate: transactionDate,
      collectionType: json['collectionType'] as String? ?? 'R',
      compulsorySavingSummaryId: _nonZero(
        _int(json['compulsorySavingSummaryId']),
      ),
      compulsorySavingCollectionAmount: _money(
        json['compulsorySavingCollectionAmount'],
      ),
      compulsorySavingRefund: _money(json['compulsorySavingRefund']),
      volunteerSavingSummaryId: _nonZero(
        _int(json['volunteerSavingSummaryId']),
      ),
      volunteerSavingCollectionAmount: _money(
        json['volunteerSavingCollectionAmount'],
      ),
      volunteerSavingRefund: _money(json['volunteerSavingRefund']),
      loans: [
        for (final l in list(['loans', 'loan']))
          LoanCollection(
            loanSummaryId: _int(l['loanSummaryId']) ?? 0,
            collectionAmount: _money(l['loanCollectionAmount']),
            rebateAmount: _money(l['loanRebateAmount']),
          ),
      ],
      dps: [
        for (final d in list(['dps']))
          TermCollection(
            summaryId: _int(d['dpsSummaryId']) ?? 0,
            collectionAmount: _money(d['dpsCollectionAmount']),
            refund: _money(d['dpsRefund']),
            kind: TermKind.dps,
          ),
      ],
      fdr: [
        for (final f in list(['fdr']))
          TermCollection(
            summaryId: _int(f['fdrSummaryId']) ?? 0,
            collectionAmount: _money(f['fdrCollectionAmount']),
            refund: _money(f['fdrRefund']),
            kind: TermKind.fdr,
          ),
      ],
    );
  }

  static int? _int(Object? value) => switch (value) {
    final num n => n.toInt(),
    final String s => int.tryParse(s.trim()),
    _ => null,
  };

  static double _money(Object? value) => switch (value) {
    final num n => n.toDouble(),
    final String s => double.tryParse(s.trim()) ?? 0,
    _ => 0,
  };

  /// [toJson] writes a missing summary id as `0`; read that back as missing.
  static int? _nonZero(int? id) => (id == null || id == 0) ? null : id;

  final int officeId;
  final int groupId;
  final int memberId;

  /// The officer's chosen working date, not the device clock.
  final DateTime transactionDate;
  final String collectionType;

  final int? compulsorySavingSummaryId;
  final double compulsorySavingCollectionAmount;
  final double compulsorySavingRefund;

  final int? volunteerSavingSummaryId;
  final double volunteerSavingCollectionAmount;
  final double volunteerSavingRefund;

  final List<LoanCollection> loans;
  final List<TermCollection> dps;
  final List<TermCollection> fdr;

  /// Cash in for this visit. A loan rebate counts, as the collection brief
  /// specifies (TASK-001); if COAST confirms it is a waiver rather than cash,
  /// drop [rebateTotal] here and in the form's cash in.
  double get total =>
      compulsorySavingCollectionAmount +
          volunteerSavingCollectionAmount +
          loans.fold<double>(0, (sum, l) => sum + l.collectionAmount) +
          rebateTotal +
          dps.fold<double>(0, (sum, d) => sum + d.collectionAmount) +
          fdr.fold<double>(0, (sum, f) => sum + f.collectionAmount);

  double get loanTotal =>
      loans.fold<double>(0, (sum, l) => sum + l.collectionAmount);

  double get rebateTotal =>
      loans.fold<double>(0, (sum, l) => sum + l.rebateAmount);

  double get termTotal =>
      dps.fold<double>(0, (sum, d) => sum + d.collectionAmount) +
          fdr.fold<double>(0, (sum, f) => sum + f.collectionAmount);

  /// Amounts go on the wire as **whole taka** (JSON integers). Verified
  /// 06 Oct 2026: the server binds them as `Int32` and refuses `1000.0` with
  /// a 400. The form only accepts whole taka, so rounding here changes
  /// nothing — it guards the wire shape.
  ///
  /// **Nothing entered goes as `null`, never `0`.** A saving the officer did
  /// not touch (no collection and no refund) sends a null amount *and* a null
  /// summary id, so the server has no reason to open a summary for it. A
  /// summary id is only sent alongside a real amount. `0` for the id still
  /// means "no summary yet" when money *is* being taken for a member who has
  /// none.
  Map<String, dynamic> toJson() {
    final hasCompulsory =
        _taka(compulsorySavingCollectionAmount) != 0 ||
            _taka(compulsorySavingRefund) != 0;
    final hasVoluntary =
        _taka(volunteerSavingCollectionAmount) != 0 ||
            _taka(volunteerSavingRefund) != 0;

    return {
      'officeId': officeId,
      'groupId': groupId,
      'memberId': memberId,
      // ISO 8601. The spec's MM/dd/yyyy was refused by the live server on
      // 06 Oct 2026 (400: not convertible to DateTime) — see AppDate.request.
      'transactionDate': AppDate.request(transactionDate),
      'collectionType': collectionType,
      // "M" for mobile, per the spec.
      'sourceBy': 'M',
      'compulsorySavingSummaryId': hasCompulsory
          ? (compulsorySavingSummaryId ?? 0)
          : null,
      'compulsorySavingCollectionAmount': _takaOrNull(
        compulsorySavingCollectionAmount,
      ),
      'compulsorySavingRefund': _takaOrNull(compulsorySavingRefund),
      // Note the spec's spelling: "volunteer", not "voluntary" — which is the
      // word the export uses for the same thing. Kept as the spec has it.
      'volunteerSavingSummaryId': hasVoluntary
          ? (volunteerSavingSummaryId ?? 0)
          : null,
      'volunteerSavingCollectionAmount': _takaOrNull(
        volunteerSavingCollectionAmount,
      ),
      'volunteerSavingRefund': _takaOrNull(volunteerSavingRefund),
      // `loans`, not the spec's `loan` — the vendor's field name for this list,
      // confirmed from the collection contract.
      'loans': [for (final loan in loans) loan.toJson()],
      'dps': [for (final entry in dps) entry.toJson()],
      'fdr': [for (final entry in fdr) entry.toJson()],
    };
  }

  @override
  List<Object?> get props => [memberId, transactionDate, total];
}

class LoanCollection extends Equatable {
  const LoanCollection({
    required this.loanSummaryId,
    required this.collectionAmount,
    this.rebateAmount = 0,
  });

  final int loanSummaryId;
  final double collectionAmount;
  final double rebateAmount;

  Map<String, dynamic> toJson() => {
    'loanSummaryId': loanSummaryId,
    'loanCollectionAmount': _takaOrNull(collectionAmount),
    'loanRebateAmount': _takaOrNull(rebateAmount),
  };

  @override
  List<Object?> get props => [loanSummaryId, collectionAmount, rebateAmount];
}

/// DPS and FDR share a shape in the spec, differing only by field prefix.
class TermCollection extends Equatable {
  const TermCollection({
    required this.summaryId,
    required this.collectionAmount,
    this.refund = 0,
    required this.kind,
  });

  final int summaryId;
  final double collectionAmount;
  final double refund;
  final TermKind kind;

  Map<String, dynamic> toJson() => switch (kind) {
    TermKind.dps => {
      'dpsSummaryId': summaryId,
      'dpsCollectionAmount': _takaOrNull(collectionAmount),
      'dpsRefund': _takaOrNull(refund),
    },
    TermKind.fdr => {
      'fdrSummaryId': summaryId,
      'fdrCollectionAmount': _takaOrNull(collectionAmount),
      'fdrRefund': _takaOrNull(refund),
    },
  };

  @override
  List<Object?> get props => [summaryId, collectionAmount, refund, kind];
}

enum TermKind { dps, fdr }

/// A whole-taka amount for the wire — see [CollectionPayload.toJson].
int _taka(double amount) => amount.round();

/// As [_taka], but an amount that rounds to nothing is `null` — "not entered".
int? _takaOrNull(double amount) {
  final whole = _taka(amount);
  return whole == 0 ? null : whole;
}