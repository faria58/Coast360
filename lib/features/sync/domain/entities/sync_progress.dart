import 'package:equatable/equatable.dart';

import '../../../../core/resources/failure.dart';

/// How one register fared during a pull.
enum RegisterSyncOutcome {
  pending,
  downloading,
  done,

  /// Completed with 200 but contained no groups and no members.
  ///
  /// This is its own outcome rather than a success because the server returns
  /// exactly this for an unknown `registerId` — an empty branch and a typo are
  /// indistinguishable from the response alone. Surfacing it lets the officer
  /// see that a register came back empty instead of silently showing them a
  /// blank collection sheet.
  empty,

  failed,
}

class RegisterSyncState extends Equatable {
  const RegisterSyncState({
    required this.registerId,
    required this.registerName,
    this.outcome = RegisterSyncOutcome.pending,
    this.memberCount = 0,
    this.groupCount = 0,
    this.failure,
  });

  final int registerId;
  final String registerName;
  final RegisterSyncOutcome outcome;
  final int memberCount;
  final int groupCount;
  final Failure? failure;

  RegisterSyncState copyWith({
    RegisterSyncOutcome? outcome,
    int? memberCount,
    int? groupCount,
    Failure? failure,
  }) => RegisterSyncState(
    registerId: registerId,
    registerName: registerName,
    outcome: outcome ?? this.outcome,
    memberCount: memberCount ?? this.memberCount,
    groupCount: groupCount ?? this.groupCount,
    failure: failure ?? this.failure,
  );

  @override
  List<Object?> get props => [
    registerId,
    outcome,
    memberCount,
    groupCount,
    failure?.message,
  ];
}

/// Progress across a whole pull.
class SyncProgress extends Equatable {
  const SyncProgress({
    this.registers = const [],
    this.finished = false,
    this.noRegistersAssigned = false,
    this.discoveredMembers = 0,
  });

  final List<RegisterSyncState> registers;
  final bool finished;

  /// The server answered, and the officer has neither registers nor members.
  ///
  /// Distinct from a failed pull: nothing is wrong with the device or the
  /// connection, and retrying will not help. It means the account has not been
  /// given anything to collect against.
  ///
  /// A CDO account (registers null, members present) is **not** this case — the
  /// members arrive in the same discovery response, so [discoveredMembers] is
  /// non-zero and this stays false.
  final bool noRegistersAssigned;

  /// How many members the discovery response carried.
  ///
  /// A field/CDO account has no registers but does get every group and member
  /// in the same `BulkProcess/Export` response, so this is what tells the two
  /// empty-register cases apart.
  final int discoveredMembers;

  int get done => registers
      .where(
        (r) =>
            r.outcome == RegisterSyncOutcome.done ||
            r.outcome == RegisterSyncOutcome.empty,
      )
      .length;

  int get total => registers.length;

  int get totalMembers => registers.fold(0, (sum, r) => sum + r.memberCount);

  /// Registers that failed outright. A pull is reported as partially successful
  /// rather than all-or-nothing, because a field officer with four of five
  /// registers downloaded can still work their route.
  List<RegisterSyncState> get failed =>
      registers.where((r) => r.outcome == RegisterSyncOutcome.failed).toList();

  List<RegisterSyncState> get empties =>
      registers.where((r) => r.outcome == RegisterSyncOutcome.empty).toList();

  @override
  List<Object?> get props => [
    registers,
    finished,
    noRegistersAssigned,
    discoveredMembers,
  ];
}
