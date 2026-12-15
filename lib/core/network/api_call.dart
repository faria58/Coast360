import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../resources/failure.dart';
import 'api_envelope.dart';

/// Runs a request and reduces it to `Either<Failure, T>`.
///
/// Both Dio clients are configured with `validateStatus: (_) => true`, so a
/// non-2xx response arrives here as a normal [Response] rather than a thrown
/// [DioException]. That is deliberate: this API answers a wrong password with
/// HTTP 404 and puts the real reason in the body, so throwing on status would
/// discard exactly the information needed to tell "wrong password" from "route
/// does not exist".
///
/// The order of checks below is the whole point:
///   1. transport failure  → offline
///   2. body has an envelope → trust `envelope.statusCode`, ignore HTTP status
///   3. no envelope, non-2xx → a genuinely missing route
Future<Either<Failure, T>> callApi<T>({
  required Future<Response<dynamic>> Function() request,
  required FutureOr<T> Function(Object data) parse,
}) async {
  try {
    final response = await request();
    final body = response.data;

    final hasEnvelope = body is Map<String, dynamic> &&
        (body.containsKey('statusCode') ||
            body.containsKey('StatusCode') ||
            body.containsKey('statuscode'));

    if (hasEnvelope) {
      final ApiEnvelope<T> envelope;
      try {
        envelope = await ApiEnvelope.fromJsonAsync<T>(body, parse);
      } catch (error, stackTrace) {
        return left(
          Failure(
            message: 'Could not read the server response: $error',
            error: error,
            stackTrace: stackTrace,
          ),
        );
      }

      if (!envelope.isSuccess) {
        return left(Failure.fromEnvelope(envelope));
      }

      final data = envelope.data;
      if (data == null) {
        return left(
          Failure(
            message: envelope.message.isEmpty
                ? 'The server returned no data.'
                : envelope.message,
            kind: FailureKind.server,
          ),
        );
      }

      return right(data);
    }

    // No envelope. Anything non-2xx here is the route itself being absent —
    // which is the current state of every /collection/* upload path.
    final status = response.statusCode ?? 0;
    if (status == 404) {
      return left(
        Failure(
          message: 'This feature is not available on the server yet.',
          kind: FailureKind.routeMissing,
        ),
      );
    }
    if (status < 200 || status >= 300) {
      String? serverError;
      if (body is Map) {
        serverError = Failure.problemMessage(body);
        if (serverError == null) {
          final errorDesc = body['error_description']?.toString();
          final err = body['error']?.toString();
          if (errorDesc != null && errorDesc.trim().isNotEmpty) {
            serverError = (err != null && err.trim().isNotEmpty)
                ? '$err: ${errorDesc.trim()}'
                : errorDesc.trim();
          } else {
            serverError = (body['message'] ??
                    body['Message'] ??
                    body['error'] ??
                    body['detail'] ??
                    body['title'])
                ?.toString();
          }
        }
      } else if (body is String && body.trim().isNotEmpty) {
        final trimmed = body.trim();
        if (trimmed.startsWith('<')) {
          final titleMatch = RegExp(
            r'<title>(.*?)</title>',
            caseSensitive: false,
          ).firstMatch(trimmed);
          if (titleMatch != null &&
              titleMatch.group(1)?.trim().isNotEmpty == true) {
            serverError = titleMatch.group(1)!.trim();
          }
        } else {
          serverError = trimmed;
        }
      }

      return left(
        Failure(
          message: serverError ??
              'The server returned an unexpected response ($status).',
          kind: status == 401 || status == 403
              ? FailureKind.unauthorised
              : FailureKind.server,
        ),
      );
    }

    return left(
      Failure(message: 'The server returned an unexpected response.'),
    );
  } on DioException catch (error, stackTrace) {
    return left(Failure.fromDio(error, stackTrace));
  } catch (error, stackTrace) {
    return left(Failure(error: error, stackTrace: stackTrace));
  }
}
