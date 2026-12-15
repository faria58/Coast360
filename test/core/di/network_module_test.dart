import 'package:flutter_test/flutter_test.dart';

import 'package:coast_mfi/core/di/network_module.dart';

void main() {
  group('redactLogLine', () {
    test('masks a JSON password value', () {
      final line = 'data: {"userId":"4899","password":"1abc#CSF"}';
      final redacted = redactLogLine(line);
      expect(redacted, isNot(contains('1abc#CSF')));
      expect(redacted, contains('"password":"***"'));
    });

    test('masks a token in a query string URL', () {
      final line =
          'uri: http://192.168.0.68:800/api/v1/account/RefreshTokenWithModuleMenu?moduleId=4&roleId=27&token=eyJhbGci';
      final redacted = redactLogLine(line);
      expect(redacted, isNot(contains('eyJhbGci')));
      expect(redacted, contains('token=***'));
      expect(redacted, contains('moduleId=4'));
    });

    test('masks authToken and refresh_token JSON fields', () {
      final redacted = redactLogLine(
        'data: {"authToken":"abc.def","refresh_token":"xyz","message":"ok"}',
      );
      expect(redacted, isNot(contains('abc.def')));
      expect(redacted, isNot(contains('xyz')));
      expect(redacted, contains('"authToken":"***"'));
      expect(redacted, contains('"refresh_token":"***"'));
    });

    test('masks secrets in a request body logged as a Dart map', () {
      // LogInterceptor prints options.data with toString(), not as JSON.
      final redacted = redactLogLine(
        '{moduleId: 4, roleId: 27, token: eyJhbGci.abc.def}',
      );
      expect(redacted, isNot(contains('eyJhbGci')));
      expect(redacted, contains('token: ***'));
      expect(redacted, contains('roleId: 27'));

      final login = redactLogLine('{userId: 4899, password: 1abc#CSF}');
      expect(login, isNot(contains('1abc#CSF')));
      expect(login, contains('userId: 4899'));
    });

    test('masks the bearer on a logged Authorization header', () {
      final redacted = redactLogLine(' Authorization: Bearer eyJhbGci.abc.def');
      expect(redacted, isNot(contains('eyJhbGci')));
      expect(redacted, contains('Authorization: Bearer ***'));
    });

    test('leaves ordinary field names and values untouched', () {
      final line = 'data: {"groupId":1,"memberName":"Test Rupa"}';
      final redacted = redactLogLine(line);
      expect(redacted, contains('"memberName":"Test Rupa"'));
      expect(redacted, contains('"groupId":1'));
    });
  });
}