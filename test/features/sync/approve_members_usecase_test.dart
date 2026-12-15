import 'dart:convert';
import 'dart:typed_data';

import 'package:coast_mfi/core/database/app_database.dart';
import 'package:coast_mfi/core/database/daos/collection_dao.dart';
import 'package:coast_mfi/core/database/daos/submission_dao.dart';
import 'package:coast_mfi/core/database/tables/outbox_tables.dart';
import 'package:coast_mfi/core/services/working_date_service.dart';
import 'package:coast_mfi/features/member_entry/data/data_sources/remote/member_remote_data_source.dart';
import 'package:coast_mfi/features/sync/domain/usecases/approve_members_usecase.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;
  FormData? lastFormData;
  String? lastPath;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final data = options.data;
    if (data is FormData) lastFormData = data;
    lastPath = options.path;
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late AppDatabase db;
  late CollectionDao collectionDao;
  late SubmissionDao submissionDao;

  final workingDate = DateTime(2026, 8, 3);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    collectionDao = CollectionDao(db);
    submissionDao = SubmissionDao(db);
  });

  tearDown(() => db.close());

  ResponseBody json(Object? data, {int statusCode = 200, String message = ''}) =>
      ResponseBody.fromString(
        jsonEncode({'statusCode': statusCode, 'message': message, 'data': data}),
        200,
        headers: const {
          'content-type': ['application/json; charset=utf-8'],
        },
      );

  (MemberRemoteDataSource, _RecordingAdapter) remote(
    ResponseBody Function(RequestOptions) handler,
  ) {
    final dio = Dio(BaseOptions(baseUrl: 'http://coast.local/api/v1/'));
    dio.options = dio.options.copyWith(validateStatus: (_) => true);
    final adapter = _RecordingAdapter(handler);
    dio.httpClientAdapter = adapter;
    return (MemberRemoteDataSource(dio), adapter);
  }

  test('submits queued member to member/add and marks synced', () async {
    final (ds, adapter) = remote(
      (_) => json({'memberCode': 'C-101', 'memberName': 'Rina Akter'}),
    );
    final usecase = ApproveMembersUsecase(collectionDao, ds);

    await submissionDao.enqueue(
      type: OutboxType.memberEntry,
      workingDate: workingDate,
      payload: {'memberName': 'Rina Akter', 'groupId': 12},
    );

    final result = await usecase();

    expect(result.approved, 1);
    expect(result.failed, 0);
    expect(result.remaining, 0);
    expect(adapter.lastPath, 'member/add');

    final entries = await db.select(db.outboxEntries).get();
    expect(entries.single.status, OutboxStatus.synced);
  });

  test('server rejection marks entry as failed', () async {
    final (ds, _) = remote(
      (_) => json(null, statusCode: 400, message: 'Member already registered'),
    );
    final usecase = ApproveMembersUsecase(collectionDao, ds);

    await submissionDao.enqueue(
      type: OutboxType.memberEntry,
      workingDate: workingDate,
      payload: {'memberName': 'Rina Akter', 'groupId': 12},
    );

    final result = await usecase();

    expect(result.approved, 0);
    expect(result.failed, 1);
    expect(result.failure?.message, 'Member already registered');

    final entries = await db.select(db.outboxEntries).get();
    expect(entries.single.status, OutboxStatus.failed);
    expect(entries.single.lastError, 'Member already registered');
    expect(entries.single.attempts, 1);
  });

  test('network failure marks entry as retryable (pending)', () async {
    final (ds, _) = remote((options) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      );
    });
    final usecase = ApproveMembersUsecase(collectionDao, ds);

    await submissionDao.enqueue(
      type: OutboxType.memberEntry,
      workingDate: workingDate,
      payload: {'memberName': 'Rina Akter', 'groupId': 12},
    );

    final result = await usecase();

    expect(result.approved, 0);
    expect(result.failed, 1);

    final entries = await db.select(db.outboxEntries).get();
    expect(entries.single.status, OutboxStatus.pending);
    expect(entries.single.attempts, 1);
  });

  test('does not submit or modify collection entries', () async {
    final (ds, adapter) = remote((_) => json(null));
    final usecase = ApproveMembersUsecase(collectionDao, ds);

    await db.into(db.outboxEntries).insert(
          OutboxEntriesCompanion.insert(
            type: OutboxType.collection,
            payloadJson: jsonEncode({'memberId': 1}),
            idempotencyKey: 'col-1',
            createdAt: DateTime.now(),
            workingDate: workingDate,
          ),
        );

    final result = await usecase();

    expect(result.approved, 0);
    expect(adapter.lastPath, isNull);

    final entries = await db.select(db.outboxEntries).get();
    expect(entries.single.status, OutboxStatus.pending);
  });

  test('can approve a single member entry by entryId', () async {
    final (ds, _) = remote((_) => json({'ok': true}));
    final usecase = ApproveMembersUsecase(collectionDao, ds);

    final id1 = await submissionDao.enqueue(
      type: OutboxType.memberEntry,
      workingDate: workingDate,
      payload: {'memberName': 'Member One'},
    );
    await submissionDao.enqueue(
      type: OutboxType.memberEntry,
      workingDate: workingDate,
      payload: {'memberName': 'Member Two'},
    );

    final result = await usecase(entryId: id1);

    expect(result.approved, 1);
    final row1 = await (db.select(db.outboxEntries)..where((t) => t.id.equals(id1))).getSingle();
    expect(row1.status, OutboxStatus.synced);

    final row2 = await (db.select(db.outboxEntries)..where((t) => t.id.isNotValue(id1))).getSingle();
    expect(row2.status, OutboxStatus.pending);
  });

  test('corrupted payload is marked failed without crashing', () async {
    final (ds, _) = remote((_) => json(null));
    final usecase = ApproveMembersUsecase(collectionDao, ds);

    await db.into(db.outboxEntries).insert(
          OutboxEntriesCompanion.insert(
            type: OutboxType.memberEntry,
            payloadJson: 'invalid-json',
            idempotencyKey: 'corrupt-1',
            createdAt: DateTime.now(),
            workingDate: workingDate,
          ),
        );

    final result = await usecase();

    expect(result.failed, 1);
    final entries = await db.select(db.outboxEntries).get();
    expect(entries.single.status, OutboxStatus.failed);
    expect(entries.single.lastError, 'Saved member data could not be read.');
  });

  test('updates admissionDate and transactionDate to server date and injects required defaults', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final (ds, adapter) = remote((_) => json({'memberCode': 'C-101'}));
    final dateService = WorkingDateService(prefs);
    await dateService.setServerTransactionDate(DateTime(2026, 8, 16));

    final usecase = ApproveMembersUsecase(
      collectionDao,
      ds,
      workingDate: dateService,
    );

    await submissionDao.enqueue(
      type: OutboxType.memberEntry,
      workingDate: workingDate,
      payload: {'memberName': 'Rina Akter', 'groupId': 12},
    );

    final result = await usecase();
    expect(result.approved, 1);

    final formFields = Map.fromEntries(
      adapter.lastFormData!.fields.map((f) => MapEntry(f.key, f.value)),
    );
    expect(formFields.containsKey('transactionDate'), isFalse);
    expect(formFields.containsKey('TransactionDate'), isFalse);
    expect(formFields['admissionDate'], '2026-08-16');
    expect(formFields['admissionFee'], '10');
    expect(formFields['passbookFee'], '10');
    expect(formFields['securitySavingTarget'], '10');
    expect(formFields['volunteerSavingTarget'], '10');
    expect(formFields['presentCountryId'], '1');
    expect(formFields['permanentCountryId'], '1');
    expect(formFields['isRenter'], 'false');
  });
}
