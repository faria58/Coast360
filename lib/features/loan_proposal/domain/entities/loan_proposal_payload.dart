import 'package:equatable/equatable.dart';

/// A loan proposal as it is queued on the device.
///
/// There is no submission endpoint, so these keys are this app's own naming,
/// not the server's. They are also what is already sitting in officers'
/// queues, which is why [toJson] must keep exactly the keys `LoanProposalCubit`
/// wrote before this class existed — and [fromJson] must read them back — so
/// that a proposal queued before an app update can still be edited after it.
class LoanProposalPayload extends Equatable {
  const LoanProposalPayload({
    required this.groupId,
    required this.memberId,
    required this.memberCode,
    required this.componentId,
    required this.purposeId,
    required this.proposedAmount,
    this.employment = const {},
    this.guarantors = const [],
    this.notes,
  });

  /// Reads a queued proposal back. Lenient: ids may arrive as numbers or text,
  /// and `notes` / `guarantors` / `employment` may be missing.
  factory LoanProposalPayload.fromJson(Map<String, dynamic> json) {
    int id(String key) => switch (json[key]) {
      final num n => n.toInt(),
      final String s => int.tryParse(s.trim()) ?? 0,
      _ => 0,
    };

    final employment = json['employment'];
    final guarantors = json['guarantors'];
    final notes = json['notes'];

    return LoanProposalPayload(
      groupId: id('groupId'),
      memberId: id('memberId'),
      memberCode: (json['memberCode'] ?? '').toString(),
      componentId: id('componentId'),
      purposeId: id('purposeId'),
      proposedAmount: switch (json['proposedAmount']) {
        final num n => n.toDouble(),
        final String s => double.tryParse(s.trim()) ?? 0,
        _ => 0,
      },
      employment: {
        if (employment is Map)
          for (final e in employment.entries)
            e.key.toString(): switch (e.value) {
              final num n => n.toInt(),
              final String s => int.tryParse(s.trim()) ?? 0,
              _ => 0,
            },
      },
      guarantors: [
        if (guarantors is List)
          for (final g in guarantors)
            if (g is Map)
              {for (final e in g.entries) e.key.toString(): '${e.value}'},
      ],
      notes: notes is String && notes.trim().isNotEmpty ? notes : null,
    );
  }

  final int groupId;
  final int memberId;
  final String memberCode;
  final int componentId;
  final int purposeId;
  final double proposedAmount;

  /// Head counts by employment kind, keyed as the form's grid keys them.
  final Map<String, int> employment;
  final List<Map<String, String>> guarantors;
  final String? notes;

  /// The queued shape — the same keys, in the same order, as before.
  Map<String, dynamic> toJson() => {
    'groupId': groupId,
    'memberId': memberId,
    'memberCode': memberCode,
    'componentId': componentId,
    'purposeId': purposeId,
    'proposedAmount': proposedAmount,
    'employment': employment,
    'guarantors': guarantors,
    'notes': notes,
  };

  @override
  List<Object?> get props => [
    groupId,
    memberId,
    memberCode,
    componentId,
    purposeId,
    proposedAmount,
    employment,
    guarantors,
    notes,
  ];
}
