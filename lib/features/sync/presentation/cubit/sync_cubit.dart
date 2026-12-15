import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/collection_dao.dart';
import '../../../../core/database/tables/outbox_tables.dart';
import '../../../../core/services/connectivity_service.dart';
import '../../../../core/database/daos/sync_dao.dart';
import '../../../collection/domain/entities/collection_payload.dart';
import '../../../collection/domain/usecases/push_outbox_usecase.dart';
import '../../../collection/presentation/cubit/collection_sheet_cubit.dart';
import '../../domain/entities/sync_progress.dart';
import '../../domain/usecases/approve_members_usecase.dart';
import '../../domain/usecases/edit_queued_entry_usecase.dart';
import '../../domain/usecases/pull_sync_usecase.dart';

/// Returned by [SyncCubit.pull] / [SyncCubit.pullRegister] when a sync cannot
/// run because collections or members are still waiting to upload.
///
/// Carries what the UI needs to explain itself: how much work is unsent, and —
/// when the block came from switching away from a register — which register it
/// belongs to. A field/CDO account has no register name, so that is null.
class RegisterPullBlocked {
  const RegisterPullBlocked({this.registerName, required this.pendingCount});

  /// The register whose work has not been uploaded, or null for a field account.
  final String? registerName;

  /// Collections and member registrations still in the queue.
  final int pendingCount;
}

class SyncViewState {
  const SyncViewState({
    this.progress,
    this.running = false,
    this.registers = const [],
    this.groups = const [],
    this.memberCount = 0,
    this.outbox = const [],
    this.pushing = false,
    this.approving = false,
    this.lastPush,
    this.lastApprove,
    this.online = false,
  });

  /// Null until a pull has been run in this session.
  final SyncProgress? progress;
  final bool running;

  /// What is currently on the device, so the screen has something to show
  /// before any sync is triggered.
  final List<RegisterRow> registers;

  /// Groups on the device for field/CDO accounts (under registerId 0).
  final List<GroupRow> groups;

  /// Members on the device. A field/CDO account has none of the registers above
  /// but plenty of these, so this is what tells the two empty-register states
  /// apart on the Sync screen.
  final int memberCount;

  /// Everything recorded locally, newest first, joined to its member and group
  /// so the queue can be read without decoding JSON.
  final List<OutboxEntryView> outbox;
  final bool pushing;
  final bool approving;
  final PushResult? lastPush;
  final ApproveMembersResult? lastApprove;

  /// Sync needs a connection. The buttons are disabled rather than allowed to
  /// fail, so an officer is not left wondering whether a tap did anything.
  final bool online;

  int get pendingCount => outbox.where((e) => !e.isSynced).length;

  /// Queued work with no endpoint to send it to — loan proposals.
  /// (Member registrations have POST member/add so they are not counted here).
  int get awaitingEndpointCount =>
      outbox.where((e) => e.entry.type == OutboxType.loanProposal && !e.isSynced).length;

  bool get hasPendingCollections =>
      outbox.any((e) => e.isCollection && !e.isSynced);

  bool get hasPendingMembers =>
      outbox.any((e) => e.entry.type == OutboxType.memberEntry && !e.isSynced);

  SyncViewState copyWith({
    SyncProgress? progress,
    bool? running,
    List<RegisterRow>? registers,
    List<GroupRow>? groups,
    int? memberCount,
    List<OutboxEntryView>? outbox,
    bool? pushing,
    bool? approving,
    PushResult? lastPush,
    ApproveMembersResult? lastApprove,
    bool? online,
  }) => SyncViewState(
    progress: progress ?? this.progress,
    running: running ?? this.running,
    registers: registers ?? this.registers,
    groups: groups ?? this.groups,
    memberCount: memberCount ?? this.memberCount,
    outbox: outbox ?? this.outbox,
    pushing: pushing ?? this.pushing,
    approving: approving ?? this.approving,
    lastPush: lastPush ?? this.lastPush,
    lastApprove: lastApprove ?? this.lastApprove,
    online: online ?? this.online,
  );
}

@injectable
class SyncCubit extends Cubit<SyncViewState> implements QueuedEntryEditor {
  SyncCubit(
    this._pull,
    this._push,
    this._approveMembers,
    this._dao,
    this._collectionDao,
    this._connectivity,
    this._editQueued,
  ) : super(SyncViewState(online: _connectivity.isOnline)) {
    _connectivitySubscription = _connectivity.onStatusChanged.listen(
      (online) => emit(state.copyWith(online: online)),
    );
    _registerSubscription = _dao.watchRegisters().listen(
      (rows) => emit(state.copyWith(registers: rows)),
    );
    _groupSubscription = _dao.watchGroups(0).listen(
      (rows) => emit(state.copyWith(groups: rows)),
    );
    _memberSubscription = _dao.watchMemberCount().listen(
      (count) => emit(state.copyWith(memberCount: count)),
    );
    _outboxSubscription = _collectionDao.watchOutboxDetailed().listen(
      (rows) => emit(state.copyWith(outbox: rows)),
    );
  }


  final PullSyncUsecase _pull;
  final PushOutboxUsecase _push;
  final ApproveMembersUsecase _approveMembers;
  final SyncDao _dao;
  final CollectionDao _collectionDao;
  final ConnectivityService _connectivity;
  final EditQueuedEntryUsecase _editQueued;

  // --- Editing the queue ---------------------------------------------------
  // Local only: the queue is rewritten, nothing is sent. The list updates
  // through the outbox stream already being watched.

  @override
  Future<QueuedCollectionEdit> loadForEdit(OutboxEntryView view) =>
      _editQueued.loadCollection(view);

  @override
  Future<EditOutcome> saveEdit(
    OutboxEntryView view,
    CollectionPayload original,
    RowEntry row,
  ) => _editQueued.saveCollection(view, original, row);

  @override
  Future<EditOutcome> deleteEntry(OutboxEntryView view) =>
      _editQueued.delete(view);

  StreamSubscription<List<OutboxEntryView>>? _outboxSubscription;
  StreamSubscription<bool>? _connectivitySubscription;

  /// Refreshes a single register.
  ///
  /// The server sends the whole ~664 KB snapshot per register with no delta
  /// support, so pulling one instead of five is the only way to cut what goes
  /// over a rural connection.
  ///
  /// Two rules beyond the download itself:
  ///
  /// * **Unsent work blocks the download outright** — a refresh of the register
  ///   already on the device included, because replacing its members would pull
  ///   them out from under the queue. The download does not start and a
  ///   [RegisterPullBlocked] is returned so the UI can ask for the upload first.
  /// * **Only one register is kept on the device.** Once the new register is
  ///   safely downloaded, the register it replaced is removed, so the officer is
  ///   never looking at a mix of registers they are not working today.
  ///
  /// Returns null when the download ran (or was already running).
  Future<RegisterPullBlocked?> pullRegister(RegisterRow register) async {
    // Claim the slot synchronously, before any await, so two quick taps cannot
    // both get past the guard and start two downloads.
    if (state.running) return null;
    emit(state.copyWith(running: true, progress: const SyncProgress()));

    final pending = await _collectionDao.pendingUploadCount();
    if (pending > 0) {
      final loaded = await _dao.loadedRegisterIds();
      emit(state.copyWith(running: false));
      return RegisterPullBlocked(
        registerName: loaded.isEmpty
            ? register.name
            : _registerName(loaded.first),
        pendingCount: pending,
      );
    }

    final loaded = await _dao.loadedRegisterIds();
    final replacing = loaded.where((id) => id != register.id).toList();

    var outcome = RegisterSyncOutcome.pending;
    await for (final progress in _pull.callForRegister(
      registerId: register.id,
      registerName: register.name,
    )) {
      emit(state.copyWith(progress: progress));
      if (progress.registers.length == 1) {
        outcome = progress.registers.single.outcome;
      }
    }

    // Only once the new register is safely on the device do we drop the old
    // one: a failed download must not leave the officer with neither.
    if (outcome == RegisterSyncOutcome.done) {
      for (final id in replacing) {
        await _dao.clearRegisterData(id);
      }
    }

    emit(state.copyWith(running: false));
    return null;
  }

  /// Uploads everything that is blocking a register swap: queued collections
  /// and member registrations, one after the other.
  Future<void> uploadPending() async {
    await push();
    await approveMembers();
  }

  String _registerName(int id) {
    for (final register in state.registers) {
      if (register.id == id) return register.name;
    }
    return 'Register $id';
  }

  /// Sends queued collections.
  Future<void> push() async {
    if (state.pushing) return;
    emit(state.copyWith(pushing: true));
    final result = await _push();
    emit(state.copyWith(pushing: false, lastPush: result));
  }

  /// Submits queued member registrations to `/member/add`.
  Future<void> approveMembers({int? entryId}) async {
    if (state.approving) return;
    emit(state.copyWith(approving: true));
    final result = await _approveMembers(entryId: entryId);
    emit(state.copyWith(approving: false, lastApprove: result));
  }

  late final StreamSubscription<List<RegisterRow>> _registerSubscription;
  late final StreamSubscription<List<GroupRow>> _groupSubscription;
  late final StreamSubscription<int> _memberSubscription;
  StreamSubscription<SyncProgress>? _pullSubscription;

  /// Runs the discovery call — the register list, and a field/CDO account's
  /// members and groups. Deliberately does **not** download any register's data;
  /// that is [pullRegister], one register at a time.
  ///
  /// For a field/CDO account the discovery *is* the resync — it carries the
  /// members and groups — and it rewrites member data underneath the upload
  /// queue. So it is refused while collections or members are still waiting to
  /// upload, returning a [RegisterPullBlocked] for the UI to prompt with.
  Future<RegisterPullBlocked?> pull() async {
    // Guard against a double tap starting two concurrent pulls.
    if (state.running) return null;
    emit(state.copyWith(running: true, progress: const SyncProgress()));

    // A field/CDO account is one whose members arrived with discovery rather
    // than a register download. Read it from the device, not the emitted state,
    // so the guard cannot be skipped by a stream that has not caught up.
    final registers = await _dao.allRegisters();
    final members = await _dao.watchMemberCount().first;
    if (members > 0 && registers.isEmpty) {
      final pending = await _collectionDao.pendingUploadCount();
      if (pending > 0) {
        emit(state.copyWith(running: false));
        return RegisterPullBlocked(pendingCount: pending);
      }
    }

    final completer = Completer<void>();
    _pullSubscription = _pull().listen(
      (progress) => emit(state.copyWith(progress: progress)),
      onDone: () {
        emit(state.copyWith(running: false));
        if (!completer.isCompleted) completer.complete();
      },
      onError: (Object _) {
        emit(state.copyWith(running: false));
        if (!completer.isCompleted) completer.complete();
      },
    );

    await completer.future;
    return null;
  }

  @override
  Future<void> close() {
    _registerSubscription.cancel();
    _groupSubscription.cancel();
    _memberSubscription.cancel();
    _outboxSubscription?.cancel();
    _connectivitySubscription?.cancel();
    _pullSubscription?.cancel();
    return super.close();
  }
}
