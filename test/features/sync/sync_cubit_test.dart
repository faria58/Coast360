import 'dart:async';

import 'package:coast_mfi/core/database/app_database.dart';
import 'package:coast_mfi/core/database/daos/collection_dao.dart';
import 'package:coast_mfi/core/database/daos/submission_dao.dart';
import 'package:coast_mfi/core/database/daos/sync_dao.dart';
import 'package:coast_mfi/core/database/tables/outbox_tables.dart';
import 'package:coast_mfi/core/database/daos/lookup_dao.dart';
import 'package:coast_mfi/core/services/connectivity_service.dart';
import 'package:coast_mfi/features/collection/domain/usecases/push_outbox_usecase.dart';
import 'package:coast_mfi/features/member_entry/data/data_sources/remote/member_remote_data_source.dart';
import 'package:coast_mfi/features/sync/domain/entities/sync_progress.dart';
import 'package:coast_mfi/features/sync/domain/usecases/approve_members_usecase.dart';
import 'package:coast_mfi/features/sync/domain/usecases/edit_queued_entry_usecase.dart';
import 'package:coast_mfi/features/sync/domain/usecases/pull_sync_usecase.dart';
import 'package:coast_mfi/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeConnectivityService implements ConnectivityService {
  final _controller = StreamController<bool>.broadcast();

  @override
  bool isOnline = true;

  @override
  Stream<bool> get onStatusChanged => _controller.stream;

  @override
  Stream<void> get onReconnected => const Stream.empty();

  @override
  Future<void> dispose() async => _controller.close();
}

class _FakePullSyncUsecase implements PullSyncUsecase {
  @override
  LookupDao? get lookupDao => null;

  @override
  MemberRemoteDataSource? get memberRemote => null;

  @override
  Stream<SyncProgress> call() => const Stream.empty();

  @override
  Stream<SyncProgress> callForRegister({
    required int registerId,
    required String registerName,
  }) async* {
    yield SyncProgress(
      registers: [
        RegisterSyncState(
          registerId: registerId,
          registerName: registerName,
          outcome: RegisterSyncOutcome.downloading,
        ),
      ],
    );
    yield SyncProgress(
      registers: [
        RegisterSyncState(
          registerId: registerId,
          registerName: registerName,
          outcome: RegisterSyncOutcome.done,
          memberCount: 1,
          groupCount: 1,
        ),
      ],
      finished: true,
    );
  }
}

class _FakePushOutboxUsecase implements PushOutboxUsecase {
  int pushCalls = 0;

  @override
  Future<PushResult> call() async {
    pushCalls++;
    return const PushResult(sent: 1);
  }
}

class _FakeApproveMembersUsecase implements ApproveMembersUsecase {
  int approveCalls = 0;
  int? lastEntryId;

  @override
  Future<ApproveMembersResult> call({int? entryId}) async {
    approveCalls++;
    lastEntryId = entryId;
    return const ApproveMembersResult(approved: 1);
  }
}

void main() {
  late AppDatabase db;
  late SyncDao syncDao;
  late CollectionDao collectionDao;
  late _FakeConnectivityService connectivity;
  late _FakePushOutboxUsecase push;
  late _FakeApproveMembersUsecase approve;
  late SyncCubit cubit;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    syncDao = SyncDao(db);
    collectionDao = CollectionDao(db);
    connectivity = _FakeConnectivityService();
    push = _FakePushOutboxUsecase();
    approve = _FakeApproveMembersUsecase();

    cubit = SyncCubit(
      _FakePullSyncUsecase(),
      push,
      approve,
      syncDao,
      collectionDao,
      connectivity,
      EditQueuedEntryUsecase(collectionDao, SubmissionDao(db), syncDao),
    );
  });

  tearDown(() async {
    await cubit.close();
    await db.close();
    await connectivity.dispose();
  });

  test('calls approveMembers and updates lastApprove', () async {
    expect(cubit.state.approving, isFalse);
    expect(cubit.state.lastApprove, isNull);

    await cubit.approveMembers(entryId: 42);

    expect(approve.approveCalls, 1);
    expect(approve.lastEntryId, 42);
    expect(cubit.state.approving, isFalse);
    expect(cubit.state.lastApprove?.approved, 1);
  });

  test('hasPendingMembers and hasPendingCollections distinguish types', () {
    final entryMember = OutboxRow(
      id: 1,
      type: OutboxType.memberEntry,
      payloadJson: '{}',
      idempotencyKey: 'm-1',
      status: OutboxStatus.pending,
      createdAt: DateTime.now(),
      workingDate: DateTime(2026, 8, 3),
      attempts: 0,
    );

    final entryCollection = OutboxRow(
      id: 2,
      type: OutboxType.collection,
      payloadJson: '{}',
      idempotencyKey: 'c-1',
      status: OutboxStatus.pending,
      createdAt: DateTime.now(),
      workingDate: DateTime(2026, 8, 3),
      attempts: 0,
    );

    final viewMember = OutboxEntryView(entry: entryMember);
    final viewCollection = OutboxEntryView(entry: entryCollection);

    final stateWithMember = cubit.state.copyWith(outbox: [viewMember]);
    expect(stateWithMember.hasPendingMembers, isTrue);
    expect(stateWithMember.hasPendingCollections, isFalse);

    final stateWithCollection = cubit.state.copyWith(outbox: [viewCollection]);
    expect(stateWithCollection.hasPendingMembers, isFalse);
    expect(stateWithCollection.hasPendingCollections, isTrue);
  });

  Future<void> seedRegister1WithMember() => db.into(db.members).insert(
        MembersCompanion.insert(
          id: const Value(1),
          groupId: 10,
          registerId: 1,
          code: 'M1',
          name: 'Member One',
        ),
      );

  test('refuses to switch registers while work is queued', () async {
    await seedRegister1WithMember();
    await db.into(db.outboxEntries).insert(
          OutboxEntriesCompanion.insert(
            type: OutboxType.collection,
            payloadJson: '{}',
            idempotencyKey: 'c-1',
            createdAt: DateTime.now(),
            workingDate: DateTime(2026, 8, 3),
          ),
        );

    final blocked = await cubit.pullRegister(RegisterRow(id: 2, name: 'Reg-02'));

    expect(blocked, isNotNull);
    expect(blocked!.pendingCount, 1);
    // Nothing was downloaded and register 1's data is untouched.
    expect(await db.select(db.members).get(), hasLength(1));
  });

  test('a swap with nothing queued clears the previous register', () async {
    await seedRegister1WithMember();

    final blocked = await cubit.pullRegister(RegisterRow(id: 2, name: 'Reg-02'));

    expect(blocked, isNull);
    // Only one register is kept on the device: the old one's members are gone.
    expect(await db.select(db.members).get(), isEmpty);
  });

  test('refuses to resync the same register while work is queued', () async {
    await seedRegister1WithMember();
    await db.into(db.outboxEntries).insert(
          OutboxEntriesCompanion.insert(
            type: OutboxType.collection,
            payloadJson: '{}',
            idempotencyKey: 'c-2',
            createdAt: DateTime.now(),
            workingDate: DateTime(2026, 8, 3),
          ),
        );

    final blocked = await cubit.pullRegister(RegisterRow(id: 1, name: 'Reg-01'));

    expect(blocked, isNotNull);
    expect(blocked!.pendingCount, 1);
    // A refresh would replace the members under the queue, so nothing ran.
    expect(await db.select(db.members).get(), hasLength(1));
  });

  test('refuses a field/CDO resync while work is queued', () async {
    // A field account: members on the device, no registers.
    await db.into(db.members).insert(
          MembersCompanion.insert(
            id: const Value(9),
            groupId: 10,
            registerId: 0,
            code: 'C1',
            name: 'CDO Member',
          ),
        );
    await db.into(db.outboxEntries).insert(
          OutboxEntriesCompanion.insert(
            type: OutboxType.collection,
            payloadJson: '{}',
            idempotencyKey: 'c-9',
            createdAt: DateTime.now(),
            workingDate: DateTime(2026, 8, 3),
          ),
        );

    final blocked = await cubit.pull();

    expect(blocked, isNotNull);
    expect(blocked!.pendingCount, 1);
    // No register is named for a field account.
    expect(blocked.registerName, isNull);
  });

  test('emits CDO groups under registerId 0', () async {
    await db.into(db.groups).insert(
          GroupsCompanion.insert(
            id: const Value(10),
            registerId: 0,
            name: 'CDO Group 1',
          ),
        );

    await expectLater(
      cubit.stream.map((s) => s.groups).where((g) => g.isNotEmpty),
      emits(hasLength(1)),
    );
  });
}

