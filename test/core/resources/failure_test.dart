import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:coast_mfi/core/resources/failure.dart';

void main() {
  group('Failure.fromDio with application/problem+json (ASP.NET)', () {
    test('surfaces per-field validation errors instead of a generic 400', () {
      final error = DioException(
        type: DioExceptionType.badResponse,
        requestOptions: RequestOptions(path: 'member/add'),
        response: Response(
          requestOptions: RequestOptions(path: 'member/add'),
          statusCode: 400,
          data: {
            'title': 'One or more validation errors occurred.',
            'status': 400,
            'errors': {
              'incomeAmt': ["The value '400.00' is not valid for IncomeAmt."],
              'presentUnionId': ['The PresentUnionId field is required.'],
            },
          },
        ),
      );

      final failure = Failure.fromDio(error);

      expect(failure.kind, FailureKind.server);
      expect(failure.message, contains("The value '400.00' is not valid"));
      expect(failure.message, contains('presentUnionId'));
      expect(failure.message, isNot(contains('unexpected response (400)')));
    });

    test('uses title and detail when no per-field errors are present', () {
      final error = DioException(
        type: DioExceptionType.badResponse,
        requestOptions: RequestOptions(path: 'member/add'),
        response: Response(
          requestOptions: RequestOptions(path: 'member/add'),
          statusCode: 500,
          data: {
            'type': 'https://tools.ietf.org/html/rfc7231#section-6.6.1',
            'title': 'An error occurred while processing your request.',
            'status': 500,
            'traceId': 'abc-123',
          },
        ),
      );

      final failure = Failure.fromDio(error);

      expect(failure.kind, FailureKind.server);
      expect(failure.message, 'An error occurred while processing your request.');
    });

    test('falls back to the raw message for non problem+json bodies', () {
      final error = DioException(
        type: DioExceptionType.badResponse,
        requestOptions: RequestOptions(path: 'account/login'),
        response: Response(
          requestOptions: RequestOptions(path: 'account/login'),
          statusCode: 404,
          data: {'message': 'Wrong password.'},
        ),
      );

      final failure = Failure.fromDio(error);

      expect(failure.kind, FailureKind.server);
      expect(failure.message, 'Wrong password.');
    });

    test('extracts PascalCase Message field from ASP.NET response', () {
      final error = DioException(
        type: DioExceptionType.badResponse,
        requestOptions: RequestOptions(path: 'account/login'),
        response: Response(
          requestOptions: RequestOptions(path: 'account/login'),
          statusCode: 400,
          data: {'Message': 'Invalid username or password.'},
        ),
      );

      final failure = Failure.fromDio(error);
      expect(failure.message, 'Invalid username or password.');
    });

    test('extracts underlying error when error.message is absent', () {
      final error = DioException(
        type: DioExceptionType.unknown,
        requestOptions: RequestOptions(path: 'account/login'),
        error: 'Cleartext HTTP traffic to 192.168.0.68 not permitted',
      );

      final failure = Failure.fromDio(error);
      expect(failure.message, contains('Cleartext HTTP traffic'));
    });

    test('surfaces non-Dio exception details directly', () {
      final failure = Failure(error: const FormatException('Invalid number format'));
      expect(failure.message, contains('Invalid number format'));
    });
  });
}