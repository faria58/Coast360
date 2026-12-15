import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:coast_mfi/core/database/app_database.dart';
import 'package:coast_mfi/core/network/token_store.dart';
import 'package:coast_mfi/core/services/working_date_service.dart';
import 'package:coast_mfi/core/utils/app_date.dart';
import 'package:coast_mfi/features/authentication/data/data_sources/remote/auth_remote_data_source.dart';
import 'package:coast_mfi/features/authentication/data/repositories/auth_repository_impl.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A Dio adapter that answers canned envelopes one at a time, so a single test
/// can drive the login → module-refresh sequence without a socket.
class _QueueAdapter implements HttpClientAdapter {
  _QueueAdapter(this._responses);

  final List<ResponseBody> _responses;
  final List<String> paths = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    paths.add('${options.method} ${options.path}');
    return _responses.removeAt(0);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _envelope(Object? data) => ResponseBody.fromString(
      jsonEncode({'statusCode': 200, 'message': '', 'data': data}),
      200,
      headers: const {
        'content-type': ['application/json; charset=utf-8'],
      },
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// The real login response captured on 07 Sep 2026, with the redacted JWTs
  /// replaced so the session can be scoped (the repository rejects an empty
  /// token).
  late Map<String, dynamic> loginData;

  setUpAll(() {
    final loginJson = jsonDecode(
      File('test/fixtures/login_response.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    loginData = (loginJson['data'] as Map<String, dynamic>)
      ..addAll({
        'token': 'login-token',
        'authToken': 'auth-token',
      });
  });

  /// Builds the repository over a canned adapter. The first response is the
  /// `auth/signin` envelope, the rest answer the calls that follow it.
  Future<(AuthRepositoryImpl, _QueueAdapter, WorkingDateService)> makeRepo(
    List<ResponseBody> responses,
  ) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final workingDate = WorkingDateService(prefs);
    final adapter = _QueueAdapter(responses);
    final dio = Dio(BaseOptions(baseUrl: 'http://coast.local/api/v1/'));
    dio.httpClientAdapter = adapter;
    // The repository wipes local data when a different officer signs in, so it
    // needs a real database. In-memory keeps each test isolated.
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    return (
      AuthRepositoryImpl(
        AuthRemoteDataSource(dio),
        TokenStore(FlutterSecureStorage()),
        prefs,
        workingDate,
        database,
      ),
      adapter,
      workingDate,
    );
  }

  test('login makes a single call and does not touch the working date',
          () async {
        final (subject, adapter, workingDate) = await makeRepo([
          _envelope(loginData),
        ]);
        final before = workingDate.current;

        final result = await subject.login(userId: '4899', password: 'x');

        expect(result.isRight(), isTrue);
        expect(adapter.paths, hasLength(1));
        expect(adapter.paths.single, contains('auth/signin'));
        expect(workingDate.current, before);
      });

  test('signs in when the server returns authToken only', () async {
    // The new `/auth/signin` API no longer sends `refreshToken`; the app must
    // accept `authToken` on its own instead of reporting a missing token.
    final authOnly = Map<String, dynamic>.from(loginData)
      ..remove('refreshToken')
      ..remove('token')
      ..['authToken'] = 'auth-token-only';

    final (subject, _, _) = await makeRepo([_envelope(authOnly)]);

    final result = await subject.login(userId: '4899', password: 'x');

    expect(result.isRight(), isTrue);
    final stored = await TokenStore(FlutterSecureStorage()).read();
    expect(stored, isNotNull);
    // The single authToken is used for both bearer slots (ports 800 and 802).
    expect(stored!.refreshToken, 'auth-token-only');
    expect(stored.rawToken, 'auth-token-only');
  });

  test('silent renewal keeps a backdated working date', () async {
    final (subject, _, workingDate) = await makeRepo([
      _envelope(loginData),
      _envelope(loginData),
    ]);
    await subject.login(userId: '4899', password: 'x');

    final chosen = DateTime(2026, 8, 3);
    await workingDate.set(chosen);

    final renewed = await subject.renew(
      StoredSession(
        refreshToken: 'old-token',
        issuedAt: DateTime.now().subtract(const Duration(hours: 1)),
        userId: '4899',
        password: 'x',
        authToken: 'auth-token',
        rawToken: 'old-token',
        moduleId: 4,
        moduleRoleId: 27,
      ),
    );

    expect(renewed, isNotNull);
    expect(workingDate.current, AppDate.dateOnly(chosen));
  });
}