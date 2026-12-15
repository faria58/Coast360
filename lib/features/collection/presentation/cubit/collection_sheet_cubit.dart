import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/collection_dao.dart';
import '../../../../core/database/daos/sync_dao.dart';
import '../../../../core/database/tables/outbox_tables.dart';
import '../../../../core/services/working_date_service.dart';
import '../../domain/entities/collection_payload.dart';
import '../../domain/entities/member_collection_form.dart';

// RowEntry and DpsEntry moved to the domain with the form that builds them;
// re-exported so the screen and row keep a single import.
export '../../domain/entities/member_collection_form.dart'
    show DpsEntry, RowEntry;

/// A member as the daily sheet needs them: identity, what is owed, and whether
/// they have already been collected from today.
class SheetMember {
  const SheetMember({
    required this.member,
    required this.loans,
    this.termSavings = const [],
    this.collection,
    this.uploadStatus,
  });

  final MemberRow member;
  final List<MemberLoanRow> loans;

  /// DPS/FDR holdings. Captured verbatim because the vendor has never populated
  /// them — see [TermSavingRow.rawJson]. Most members simply have none.
  final List<TermSavingRow> termSavings;

  /// Non-null once recorded for the working date.
  final CollectionRow? collection;

  /// Where today's collection is in the upload queue — waiting, sending,
  /// uploaded or failed. Null when nothing is recorded.
  final OutboxStatus? uploadStatus;

  bool get isCollected => collection != null;

  /// Every loan due — what the member owes today.
  ///
  /// Savings are not in it: `compulsoryAmount` / `voluntaryAmount` are the
  /// member's balances, not an instalment owed, and adding them inflated the
  /// figure by thousands.
  ///
  /// Negative loan dues are excluded: a member who has overpaid holds a credit,
  /// and letting that offset another loan's due would understate what the
  /// officer should actually be collecting.
  double get totalDue =>
      loans.where((l) => l.due > 0).fold<double>(0, (sum, l) => sum + l.due);

  bool get hasCredit => loans.any((l) => l.due < 0);
}

class CollectionSheetState {
  const CollectionSheetState({
    this.members = const [],
    this.loading = true,
    this.query = '',
    this.visible = const [],
    this.collectedCount = 0,
    this.collectedAmount = 0.0,
    this.refundedAmount = 0.0,
  });

  final List<SheetMember> members;
  final bool loading;
  final String query;
  final List<SheetMember> visible;
  final int collectedCount;
  final double collectedAmount;
  final double refundedAmount;

  static List<SheetMember> _filterVisible(
    List<SheetMember> members,
    String query,
  ) {
    if (query.trim().isEmpty) return members;
    final term = query.trim().toLowerCase();
    return members
        .where(
          (m) =>
              m.member.name.toLowerCase().contains(term) ||
              m.member.code.toLowerCase().contains(term) ||
              (m.member.contactNo ?? '').contains(term),
        )
        .toList();
  }

  static ({int count, double collected, double refunded}) _calcTotals(
    List<SheetMember> members,
  ) {
    var count = 0;
    var collected = 0.0;
    var refunded = 0.0;
    for (final m in members) {
      if (m.isCollected) {
        count++;
        final col = m.collection;
        if (col != null) {
          collected += col.totalAmount;
          refunded +=
              (col.compulsorySavingRefund) + (col.voluntarySavingRefund);
        }
      }
    }
    return (count: count, collected: collected, refunded: refunded);
  }

  CollectionSheetState copyWith({
    List<SheetMember>? members,
    bool? loading,
    String? query,
  }) {
    final nextMembers = members ?? this.members;
    final nextQuery = query ?? this.query;
    final nextVisible = (members != null || query != null)
        ? _filterVisible(nextMembers, nextQuery)
        : visible;
    final totals = (members != null)
        ? _calcTotals(nextMembers)
        : (
            count: collectedCount,
            collected: collectedAmount,
            refunded: refundedAmount,
          );

    return CollectionSheetState(
      members: nextMembers,
      loading: loading ?? this.loading,
      query: nextQuery,
      visible: nextVisible,
      collectedCount: totals.count,
      collectedAmount: totals.collected,
      refundedAmount: totals.refunded,
    );
  }
}

@injectable
class CollectionSheetCubit extends Cubit<CollectionSheetState> {
  CollectionSheetCubit(this._syncDao, this._collectionDao, this._workingDate)
    : super(const CollectionSheetState());

  final SyncDao _syncDao;
  final CollectionDao _collectionDao;
  final WorkingDateService _workingDate;

  StreamSubscription<Map<int, MemberCollectionStatus>>? _collectionSubscription;
  StreamSubscription<void>? _memberDataSubscription;

  late int _groupId;
  List<MemberRow> _members = const [];
  Map<int, List<MemberLoanRow>> _loans = const {};
  Map<int, List<TermSavingRow>> _terms = const {};
  Map<int, MemberCollectionStatus> _collections = const {};

  Future<void> load(int groupId) async {
    _groupId = groupId;
    emit(state.copyWith(loading: true));

    await _readMembers();

    // Both watched rather than fetched, because both change under an open
    // sheet: saving a collection updates it at once, and so does a download
    // on the Sync tab — the Collection tab stays alive meanwhile, and a sheet
    // that read its members once kept showing the old dues after a re-sync.
    await _collectionSubscription?.cancel();
    _collectionSubscription = _collectionDao
        .watchGroupCollectionStatus(
          groupId: groupId,
          workingDate: _workingDate.current,
        )
        .listen((collections) {
          _collections = collections;
          _rebuild();
        });

    await _memberDataSubscription?.cancel();
    _memberDataSubscription = _syncDao.watchMemberData().listen((_) async {
      await _readMembers();
      if (!isClosed) _rebuild();
    });
  }

  /// Reads the group's members with their loans and DPS. A download replaces
  /// these wholesale; today's collection records are the officer's own work
  /// and are untouched by it, so they are kept as they are.
  Future<void> _readMembers() async {
    final members = await _syncDao.membersInGroup(_groupId);
    final memberIds = members.map((m) => m.id).toList();

    // Batch query loans and term savings across all members to avoid N+1 queries.
    final allLoans = await _syncDao.loansForMembers(memberIds);
    final allTerms = await _syncDao.termSavingsForMembers(memberIds);

    final loansByMember = <int, List<MemberLoanRow>>{};
    for (final loan in allLoans) {
      loansByMember.putIfAbsent(loan.memberId, () => []).add(loan);
    }
    final termsByMember = <int, List<TermSavingRow>>{};
    for (final term in allTerms) {
      termsByMember.putIfAbsent(term.memberId, () => []).add(term);
    }

    _loans = loansByMember;
    _terms = termsByMember;
    _members = members;
  }

  void search(String query) => emit(state.copyWith(query: query));

  /// Only work still on the device shows as collected.
  ///
  /// Once a collection is uploaded the server owns it: the row goes back to
  /// what the server says the member owes, the form opens fresh, and the
  /// group's totals count only what is still waiting. A collection that is
  /// waiting, sending or failed is still the officer's to see and change.
  void _rebuild() {
    emit(
      state.copyWith(
        loading: false,
        members: [
          for (final member in _members)
            if (_collections[member.id] case final status?
                when !status.isSynced)
              SheetMember(
                member: member,
                loans: _loans[member.id] ?? const [],
                termSavings: _terms[member.id] ?? const [],
                collection: status.record,
                uploadStatus: status.outbox?.status,
              )
            else
              SheetMember(
                member: member,
                loans: _loans[member.id] ?? const [],
                termSavings: _terms[member.id] ?? const [],
              ),
        ],
      ),
    );
  }

  /// Commits one member's row. Builds the payload from what the officer
  /// entered and hands it to [save]; the network is never involved.
  ///
  /// Returns false when nothing was saved because this member's earlier entry
  /// for the day is being sent right now (see [CollectionBeingSent]).
  Future<bool> saveEntry({
    required SheetMember member,
    required RowEntry row,
    required int registerId,
    required int officeId,
    required DateTime workingDate,
  }) {
    return save(
      registerId: registerId,
      payload: buildCollectionPayload(
        row: row,
        officeId: officeId,
        groupId: member.member.groupId,
        memberId: member.member.id,
        transactionDate: workingDate,
        compulsorySummaryId: member.member.compulsorySummaryId,
        voluntarySummaryId: member.member.voluntarySummaryId,
      ),
    );
  }

  /// Commits a collection locally. Never touches the network.
  ///
  /// Returns false, having written nothing, when the member's existing entry
  /// for that date is mid-upload.
  Future<bool> save({
    required CollectionPayload payload,
    required int registerId,
  }) async {
    try {
      await _collectionDao.saveCollection(
        payload: payload,
        registerId: registerId,
      );
      return true;
    } on CollectionBeingSent {
      return false;
    }
  }

  int get groupId => _groupId;

  @override
  Future<void> close() {
    _collectionSubscription?.cancel();
    _memberDataSubscription?.cancel();
    return super.close();
  }
}
