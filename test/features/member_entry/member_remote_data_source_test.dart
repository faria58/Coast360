import 'dart:convert';
import 'dart:typed_data';

import 'package:coast_mfi/core/resources/failure.dart';
import 'package:coast_mfi/features/member_entry/data/data_sources/remote/member_remote_data_source.dart';
import 'package:coast_mfi/features/member_entry/data/models/member_dropdowns.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// A Dio adapter that records what was sent and answers with canned envelopes —
/// no socket, no HTTP. The requests still flow through dio's own transformer,
/// so `statusCode`/`data` are only honoured when body parses back as JSON.
class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;
  FormData? lastFormData;
  String? lastPath;
  Map<String, dynamic>? lastQuery;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final data = options.data;
    if (data is FormData) lastFormData = data;
    lastPath = options.path;
    lastQuery = options.queryParameters;
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  ResponseBody json(Object? data, {int statusCode = 200}) => ResponseBody.fromString(
        jsonEncode({'statusCode': statusCode, 'message': '', 'data': data}),
        200,
        headers: const {
          'content-type': ['application/json; charset=utf-8'],
        },
      );

  (MemberRemoteDataSource, _RecordingAdapter) dataSource(
    ResponseBody Function(RequestOptions) handler,
  ) {
    final dio = Dio(BaseOptions(baseUrl: 'http://coast.local/api/v1/'));
    dio.options = dio.options.copyWith(validateStatus: (_) => true);
    final adapter = _RecordingAdapter(handler);
    dio.httpClientAdapter = adapter;
    return (MemberRemoteDataSource(dio), adapter);
  }

  group('member writes are multipart with contract keys', () {
    test('posts a member with contract keys, no nulls, booleans as strings',
        () async {
      final (ds, adapter) = dataSource((_) => json(null));

      final result = await ds.addMember({
        'memberName': 'Rupa Begum',
        'isRenter': false,
        'occupationId': null,
        'presentCountryId': 1,
      });

      expect(result.isRight(), isTrue);
      final fields = {
        for (final entry in adapter.lastFormData!.fields) entry.key: entry.value,
      };
      expect(adapter.lastPath, 'member/add');
      expect(fields['memberName'], 'Rupa Begum');
      expect(fields['presentCountryId'], '1');
      expect(fields['isRenter'], 'false');
      // Nulls are dropped, they are not spelled null into the wire.
      expect(fields.containsKey('occupationId'), isFalse);
    });

    test('addMember reads the envelope data map', () async {
      final (ds, _) = dataSource(
        (_) => json({'memberName': 'Rupa', 'memberCode': 'C-001'}),
      );

      final result = await ds.addMember({'memberName': 'Rupa'});

      final data = result.getRight().toNullable();
      expect(data, isNotNull);
      expect(data!['memberCode'], 'C-001');
    });

    test('approveMember is an alias for addMember', () async {
      final (ds, adapter) = dataSource(
        (_) => json({'memberName': 'Rupa', 'memberCode': 'C-001'}),
      );

      final result = await ds.approveMember({'memberName': 'Rupa'});

      expect(result.isRight(), isTrue);
      expect(adapter.lastPath, 'member/add');
    });

    test('an unreadable image path is skipped, not fatal', () async {
      final (ds, adapter) = dataSource((_) => json(null));

      final result = await ds.addMember({
        'memberName': 'Rupa',
        'memberImg': 'C:\\no\\such\\file.jpg',
      });

      expect(result.isRight(), isTrue);
      final names = adapter.lastFormData!.fields.map((entry) => entry.key);
      expect(names, isNot(contains('memberImg')));
      expect(names, isNot(contains('MemberImg')));
    });

    test('addMember sends the admission date the server requires',
        () async {
      final (ds, adapter) = dataSource((_) => json(null));

      final result = await ds.addMember({
        'memberName': 'Rupa',
        'admissionDate': '2026-06-10',
      });

      expect(result.isRight(), isTrue);
      final fields = {
        for (final entry in adapter.lastFormData!.fields) entry.key: entry.value,
      };
      expect(adapter.lastPath, 'member/add');
      expect(fields['memberName'], 'Rupa');
      expect(fields['admissionDate'], '2026-06-10');
    });
  });

  group('problem+json validation responses', () {
    test('a 400 problem body surfaces the field errors, not a generic message',
        () async {
      final (ds, _) = dataSource(
        (_) => ResponseBody.fromString(
          jsonEncode({
            'type': 'https://tools.ietf.org/html/rfc7231#section-6.5.1',
            'title': 'One or more validation errors occurred.',
            'status': 400,
            'errors': {
              'nationalId': ['National ID already exists.'],
              'mobileNumber': ['Mobile number already exists.'],
            },
          }),
          400,
          headers: const {
            'content-type': ['application/problem+json; charset=utf-8'],
          },
        ),
      );

      final result = await ds.addMember({'memberName': 'Rupa'});

      final failure = result.getLeft().toNullable();
      expect(failure, isNotNull);
      expect(failure!.kind, FailureKind.server);
      expect(failure.message, contains('nationalId'));
      expect(failure.message, contains('National ID already exists.'));
      expect(failure.message, contains('Mobile number already exists.'));
      expect(failure.message, isNot(contains('unexpected response')));
    });
  });

  group('member dropdown options', () {
    test('MemberDropdownOption.fromJson tolerates a numeric value as text',
        () {
      final option = MemberDropdownOption.fromJson({
        'value': '27',
        'text': 'Rajshahi',
      });

      expect(option, isNotNull);
      expect(option!.value, 27);
      expect(option.text, 'Rajshahi');
      expect(option.selected, isFalse);
    });
  });
}