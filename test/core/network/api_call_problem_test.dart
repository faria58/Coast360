import 'package:coast_mfi/core/network/api_call.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// The first real collection upload (06 Oct 2026) was refused with an ASP.NET
/// problem+json 400. Its field errors are the only place the reason lives.
void main() {
  test('a problem+json rejection surfaces the server\'s own reason', () async {
    final result = await callApi<Object>(
      request: () async => Response<dynamic>(
        requestOptions: RequestOptions(path: 'collection/bulk'),
        statusCode: 400,
        data: {
          'title': r'Validation failed: $[0].transactionDate',
          'status': 400,
          'errors': {
            r'$[0].transactionDate': [
              'The JSON value could not be converted to '
                  'System.Nullable`1[System.DateTime].',
            ],
          },
        },
      ),
      parse: (data) => data,
    );

    final message = result.getLeft().toNullable()!.message;
    expect(message, contains(r'$[0].transactionDate'));
    expect(message, contains('could not be converted'));
    expect(message, isNot(contains('unexpected response')));
  });

  test('a bare non-envelope error still reads as unexpected', () async {
    final result = await callApi<Object>(
      request: () async => Response<dynamic>(
        requestOptions: RequestOptions(path: 'x'),
        statusCode: 500,
        data: '<html>…</html>',
      ),
      parse: (data) => data,
    );
    expect(result.getLeft().toNullable()!.message, contains('(500)'));
  });
}
