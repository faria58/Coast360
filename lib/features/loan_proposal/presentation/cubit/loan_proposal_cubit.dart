import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/outbox_edit.dart';
import '../../../../core/database/daos/submission_dao.dart';
import '../../../../core/database/daos/sync_dao.dart';
import '../../../../core/database/tables/outbox_tables.dart';
import '../../../../core/services/working_date_service.dart';
import '../../domain/entities/loan_proposal_payload.dart';

/// A choice a queued proposal names that the local data no longer has —
/// removed by a re-sync. The officer must pick it again before saving.
enum ProposalItem { group, member, component, purpose }

class LoanProposalState {
  const LoanProposalState({
    this.groups = const [],
    this.members = const [],
    this.components = const [],
    this.purposes = const [],
    this.group,
    this.member,
    this.memberLoans = const [],
    this.component,
    this.purpose,
    this.loading = true,
    this.outboxId,
    this.queued,
    this.missing = const {},
  });

  /// Set when editing a proposal still waiting in the upload queue.
  final int? outboxId;

  /// What was queued, for the screen to fill its free-text fields from.
  final LoanProposalPayload? queued;

  /// Choices the queued proposal named that are no longer in local data.
  final Set<ProposalItem> missing;

  bool get isEditingQueued => outboxId != null;

  final List<GroupRow> groups;
  final List<MemberRow> members;
  final List<LoanComponentRow> components;
  final List<LoanPurposeRow> purposes;

  final GroupRow? group;
  final MemberRow? member;
  final List<MemberLoanRow> memberLoans;
  final LoanComponentRow? component;
  final LoanPurposeRow? purpose;
  final bool loading;

  /// The band the proposed amount must fall inside.
  ///
  /// Read from the selected component rather than hardcoded — the live data has
  /// 22 components with genuinely different limits (the first runs 30,000 to
  /// 99,000), and the web screen shows this band to the officer as they type.
  (double, double)? get amountBand {
    final min = component?.minimumLimit;
    final max = component?.maximumLimit;
    if (min == null || max == null) return null;
    return (min, max);
  }

  double get totalSavings =>
      (member?.compulsoryAmount ?? 0) + (member?.voluntaryAmount ?? 0);

  bool get canSubmit => member != null && component != null && purpose != null;

  LoanProposalState copyWith({
    List<GroupRow>? groups,
    List<MemberRow>? members,
    List<LoanComponentRow>? components,
    List<LoanPurposeRow>? purposes,
    GroupRow? group,
    MemberRow? member,
    List<MemberLoanRow>? memberLoans,
    LoanComponentRow? component,
    LoanPurposeRow? purpose,
    bool? loading,
    bool clearMember = false,
    int? outboxId,
    LoanProposalPayload? queued,
    Set<ProposalItem>? missing,
  }) => LoanProposalState(
    groups: groups ?? this.groups,
    members: members ?? this.members,
    components: components ?? this.components,
    purposes: purposes ?? this.purposes,
    group: group ?? this.group,
    member: clearMember ? null : (member ?? this.member),
    memberLoans: clearMember ? const [] : (memberLoans ?? this.memberLoans),
    component: component ?? this.component,
    purpose: purpose ?? this.purpose,
    loading: loading ?? this.loading,
    outboxId: outboxId ?? this.outboxId,
    queued: queued ?? this.queued,
    missing: missing ?? this.missing,
  );
}

@injectable
class LoanProposalCubit extends Cubit<LoanProposalState> {
  LoanProposalCubit(this._syncDao, this._submissions, this._workingDate)
    : super(const LoanProposalState());

  final SyncDao _syncDao;
  final SubmissionDao _submissions;
  final WorkingDateService _workingDate;

  /// Everything the form needs comes from the local database — the officer can
  /// raise a proposal in a village with no signal.
  Future<void> load() async {
    final components = await _syncDao.allComponents();
    final purposes = await _syncDao.allPurposes();
    final groups = await _syncDao.allGroups();

    emit(
      state.copyWith(
        groups: groups,
        components: components,
        purposes: purposes,
        loading: false,
      ),
    );
  }

  Future<void> selectGroup(GroupRow group) async {
    final members = await _syncDao.membersInGroup(group.id);
    emit(state.copyWith(group: group, members: members, clearMember: true));
  }

  Future<void> selectMember(MemberRow member) async {
    final loans = await _syncDao.loansFor(member.id);
    emit(state.copyWith(member: member, memberLoans: loans));
  }

  void selectComponent(LoanComponentRow component) =>
      emit(state.copyWith(component: component));

  void selectPurpose(LoanPurposeRow purpose) =>
      emit(state.copyWith(purpose: purpose));

  /// Fills the form from a proposal waiting in the upload queue.
  ///
  /// Every choice is re-selected from the local data by id. One a re-sync has
  /// since removed is left empty and reported in [LoanProposalState.missing],
  /// so the officer picks it again rather than saving a stale id.
  Future<void> loadQueued(int outboxId) async {
    final row = await _submissions.queuedById(outboxId);
    if (row == null) return;
    final LoanProposalPayload queued;
    try {
      queued = LoanProposalPayload.fromJson(
        jsonDecode(row.payloadJson) as Map<String, dynamic>,
      );
    } catch (_) {
      return;
    }

    final missing = <ProposalItem>{};

    final group = state.groups.where((g) => g.id == queued.groupId).firstOrNull;
    if (group == null) {
      missing.addAll({ProposalItem.group, ProposalItem.member});
    } else {
      await selectGroup(group);
      final member = state.members
          .where((m) => m.id == queued.memberId)
          .firstOrNull;
      if (member == null) {
        missing.add(ProposalItem.member);
      } else {
        await selectMember(member);
      }
    }

    final component = state.components
        .where((c) => c.id == queued.componentId)
        .firstOrNull;
    if (component == null) missing.add(ProposalItem.component);
    final purpose = state.purposes
        .where((p) => p.id == queued.purposeId)
        .firstOrNull;
    if (purpose == null) missing.add(ProposalItem.purpose);

    emit(
      state.copyWith(
        outboxId: outboxId,
        queued: queued,
        missing: missing,
        component: component,
        purpose: purpose,
      ),
    );
  }

  /// Queues the proposal — or, when editing one, replaces it in place.
  ///
  /// There is no submission endpoint, so this is stored as the form's own JSON
  /// (see [LoanProposalPayload]) and held until the vendor supplies a
  /// contract. An edit keeps the entry's place in the queue and its working
  /// date; it is refused if the entry is no longer waiting or failed.
  Future<EditOutcome> submit({
    required double proposedAmount,
    required Map<String, int> employment,
    required List<Map<String, String>> guarantors,
    String? notes,
  }) async {
    final member = state.member!;
    final payload = LoanProposalPayload(
      groupId: member.groupId,
      memberId: member.id,
      memberCode: member.code,
      componentId: state.component!.id,
      purposeId: state.purpose!.id,
      proposedAmount: proposedAmount,
      employment: employment,
      guarantors: guarantors,
      notes: notes,
    );

    final outboxId = state.outboxId;
    if (outboxId != null) {
      return _submissions.replaceQueuedPayload(outboxId, payload.toJson());
    }

    await _submissions.enqueue(
      type: OutboxType.loanProposal,
      workingDate: _workingDate.current,
      payload: payload.toJson(),
    );
    return EditOutcome.done;
  }
}
