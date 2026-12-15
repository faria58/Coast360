import 'dart:async';

/// The response wrapper every COAST endpoint returns: `{statusCode, message, data}`.
///
/// **The HTTP status code on this API cannot be trusted.** Wrong credentials come
/// back as HTTP 404 with `{statusCode: 404, message: "Wrong password."}` rather
/// than a 401. Dio would surface that as a transport failure indistinguishable
/// from a missing route — and `/collection/*` really is a missing route — so the
/// two must be told apart by reading this envelope out of the response body,
/// whether or not Dio considered the call successful.
///
/// Success is therefore decided by [statusCode] *inside the body*, never by the
/// HTTP status.
class ApiEnvelope<T> {
  const ApiEnvelope({
    required this.statusCode,
    required this.message,
    required this.data,
  });

  final int statusCode;
  final String message;
  final T? data;

  bool get isSuccess => statusCode >= 200 && statusCode < 300;

  /// Decodes an envelope, mapping `data` with [fromData] when present.
  ///
  /// [fromData] is only called for a non-null `data`, so endpoints that return
  /// `{statusCode, message, data: null}` on failure decode cleanly instead of
  /// throwing inside the mapper.
  static ApiEnvelope<T> fromJson<T>(
    Map<String, dynamic> json,
    T Function(Object data) fromData,
  ) {
    final rawData = json['data'] ?? json['Data'];
    return ApiEnvelope<T>(
      statusCode: _readStatusCode(json),
      message: (json['message'] ?? json['Message'] ?? '').toString(),
      data: rawData == null ? null : fromData(rawData),
    );
  }

  /// Asynchronously decodes an envelope, supporting isolate-backed or async [fromData].
  static Future<ApiEnvelope<T>> fromJsonAsync<T>(
    Map<String, dynamic> json,
    FutureOr<T> Function(Object data) fromData,
  ) async {
    final rawData = json['data'] ?? json['Data'];
    return ApiEnvelope<T>(
      statusCode: _readStatusCode(json),
      message: (json['message'] ?? json['Message'] ?? '').toString(),
      data: rawData == null ? null : await fromData(rawData),
    );
  }

  /// The API has been observed sending `statusCode` as both a number and a
  /// string. Coerce rather than crash — a login that fails to parse would be
  /// indistinguishable from a login that failed.
  static int _readStatusCode(Map<String, dynamic> json) {
    final raw = json['statusCode'] ?? json['StatusCode'] ?? json['statuscode'];
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    return int.tryParse(raw?.toString() ?? '') ?? 0;
  }
}
