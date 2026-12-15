import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../network/api_envelope.dart';

/// Why a failure happened, so the UI can react differently.
///
/// The distinction that matters most is [offline]: for a field officer, no
/// connection is the normal state, not an error. It must never surface as a red
/// error, and it must never block saving work locally.
enum FailureKind {
  /// No usable network. Expected, recoverable, not the user's fault.
  offline,

  /// The server answered, and said no (bad credentials, validation, etc).
  server,

  /// Token expired or rejected. Triggers re-auth.
  unauthorised,

  /// The route does not exist. As of 07 Sep 2026 this is the expected outcome
  /// for every `/collection/*` upload, so it is worth telling apart from a
  /// generic server error when reporting sync state.
  routeMissing,

  /// Anything else — parse errors, unexpected shapes, bugs.
  unexpected,
}

class Failure {
  Failure({
    String? message,
    this.kind = FailureKind.unexpected,
    this.error,
    StackTrace? stackTrace,
  }) : message = (message != null && message.trim().isNotEmpty)
            ? message
            : (_extractMessage(error) ?? 'Something went wrong.') {
    if (kDebugMode) {
      debugPrint('Failure(${kind.name}): $message');
      if (error != null) debugPrint('Underlying failure error: $error');
      if (stackTrace != null) debugPrintStack(stackTrace: stackTrace);
    }
  }

  /// Builds a failure from a non-success [ApiEnvelope], preserving the server's
  /// own message — which is the only place the real reason lives, given the
  /// HTTP status is unreliable.
  factory Failure.fromEnvelope(ApiEnvelope<Object?> envelope) {
    final msg = envelope.message.trim();
    String? extra;
    final data = envelope.data;
    if (data != null && data is! Map) {
      final str = data.toString().trim();
      if (str.isNotEmpty && str != msg) {
        extra = str;
      }
    } else if (data is Map && data.isNotEmpty) {
      final problem = problemMessage(data);
      final mapMsg = (problem ??
              data['error_description'] ??
              data['message'] ??
              data['Message'] ??
              data['error'] ??
              data['detail'])
          ?.toString()
          .trim();
      if (mapMsg != null && mapMsg.isNotEmpty && mapMsg != msg) {
        extra = mapMsg;
      }
    }

    final fullMessage = switch ((msg.isNotEmpty, extra != null && extra.isNotEmpty)) {
      (true, true) => '$msg\n$extra',
      (true, false) => msg,
      (false, true) => extra!,
      (false, false) => 'Server error (status ${envelope.statusCode}).',
    };

    return Failure(
      message: fullMessage,
      kind: switch (envelope.statusCode) {
        401 || 403 => FailureKind.unauthorised,
        _ => FailureKind.server,
      },
    );
  }

  /// Classifies a [DioException].
  ///
  /// A 404 is deliberately *not* mapped to [routeMissing] on its own — this API
  /// returns 404 for a wrong password too. Only a 404 whose body carries no
  /// envelope message is treated as a genuinely absent route.
  factory Failure.fromDio(DioException error, [StackTrace? stackTrace]) {
    final kind = switch (error.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => FailureKind.offline,
      DioExceptionType.badResponse => _classifyResponse(error.response),
      _ => FailureKind.unexpected,
    };

    return Failure(
      message: kind == FailureKind.offline
          ? 'No connection. Your work is saved on this device.'
          : _extractMessage(error),
      kind: kind,
      error: error,
      stackTrace: stackTrace,
    );
  }

  final String message;
  final FailureKind kind;
  final Object? error;

  bool get isOffline => kind == FailureKind.offline;

  /// True when retrying later could plausibly succeed — used by the sync engine
  /// to decide whether an outbox entry stays queued or is parked as failed.
  bool get isRetryable =>
      kind == FailureKind.offline || kind == FailureKind.routeMissing;

  static FailureKind _classifyResponse(Response<dynamic>? response) {
    final status = response?.statusCode;
    if (status == 401 || status == 403) return FailureKind.unauthorised;
    if (status == 404) {
      // A 404 carrying an envelope message is the API rejecting the request
      // (e.g. "Wrong password."); a bare 404 is an absent route.
      final data = response?.data;
      final hasEnvelopeMessage =
          data is Map && (data['message']?.toString().isNotEmpty ?? false);
      return hasEnvelopeMessage ? FailureKind.server : FailureKind.routeMissing;
    }
    return FailureKind.server;
  }

  static String? _extractMessage(Object? error) {
    if (error == null) return null;

    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map) {
        final problem = problemMessage(data);
        if (problem != null) return problem;
        final errorDesc = data['error_description']?.toString();
        final err = data['error']?.toString();
        if (errorDesc != null && errorDesc.trim().isNotEmpty) {
          return (err != null && err.trim().isNotEmpty)
              ? '$err: ${errorDesc.trim()}'
              : errorDesc.trim();
        }
        final message = (data['message'] ??
                data['Message'] ??
                data['error'] ??
                data['title'] ??
                data['detail'])
            ?.toString();
        if (message != null && message.trim().isNotEmpty) return message.trim();
      } else if (data is String && data.trim().isNotEmpty) {
        final trimmed = data.trim();
        if (trimmed.startsWith('<')) {
          final titleMatch = RegExp(
            r'<title>(.*?)</title>',
            caseSensitive: false,
          ).firstMatch(trimmed);
          if (titleMatch != null &&
              titleMatch.group(1)?.trim().isNotEmpty == true) {
            return titleMatch.group(1)!.trim();
          }
        } else {
          return trimmed;
        }
      }
      if (error.message != null && error.message!.trim().isNotEmpty) {
        return error.message!.trim();
      }
      if (error.error != null) {
        return error.error.toString();
      }
      final statusCode = error.response?.statusCode;
      if (statusCode != null) {
        return 'Server returned HTTP $statusCode.';
      }
      return error.toString();
    }

    return error.toString();
  }

  /// ASP.NET `application/problem+json` validation failures arrive as
  /// `{title, status, errors: {field: [msgs]}}` with a 400 and no `message`
  /// field. Without this the officer only ever saw "The server returned an
  /// unexpected response (400)." and never the real reason.
  ///
  /// Shared by both failure paths: Dio exceptions (thrown when the client does
  /// not use `validateStatus: true`) and the envelope decoder (used by clients
  /// that answer every status with a normal-completing response).
  static String? problemMessage(Map<dynamic, dynamic> data) {
    final errors = data['errors'] ?? data['Errors'];
    if (errors is Map && errors.isNotEmpty) {
      final lines = <String>[];
      errors.forEach((field, msgs) {
        final list = msgs is List ? msgs : <Object?>[msgs];
        for (final msg in list) {
          final text = msg?.toString().trim();
          if (text != null && text.isNotEmpty) lines.add('$field: $text');
        }
      });
      if (lines.isNotEmpty) return lines.join('\n');
    }
    final title = (data['title'] ?? data['Title'])?.toString();
    final detail = (data['detail'] ?? data['Detail'])?.toString();
    if (title != null && title.isNotEmpty) {
      return (detail == null || detail.isEmpty) ? title : '$title\n$detail';
    } else if (detail != null && detail.isNotEmpty) {
      return detail;
    }
    return null;
  }

  @override
  String toString() => 'Failure(${kind.name}): $message';
}
