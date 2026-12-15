import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../core/demo/demo_mode.dart';
import '../../../core/network/api_call.dart';
import '../../../core/network/api_config.dart';
import '../../../core/resources/failure.dart';
import '../../../core/utils/upload_log.dart';
import '../domain/upload_port.dart';

/// The real upload adapter, coded to the documented (but unverified) contract.
///
/// **This will return 404 until the vendor supplies the route.** That is the
/// expected outcome today, and it is handled as [FailureKind.routeMissing] so
/// the sync centre can say "the server does not support this yet" rather than
/// showing a generic error that looks like the officer's fault.
///
/// Entries stay queued rather than being marked failed, so the moment a working
/// endpoint exists the backlog uploads on the next sync with nothing lost.
@LazySingleton(as: UploadPort, env: ['prod'])
class HttpUploadPort implements UploadPort {
  HttpUploadPort(@Named(ApiConfig.dataClient) this._dio);

  final Dio _dio;

  /// Path per the API collection. Unverified.
  static const String path = 'collection/bulk';

  @override
  Future<Either<Failure, UploadReceipt>> submitCollections(
    List<UploadItem> batch,
  ) async {
    final body = [for (final item in batch) item.payload.toJson()];
    UploadLog.line(
      'HTTP adapter — POST ${_dio.options.baseUrl}$path, '
      '${batch.length} item(s). '
      '${demoMode ? '(Demo mode: answered on the device, nothing leaves it.)' : 'THIS WRITES TO THE REAL SERVER.'}\n'
      'Request body:\n${UploadLog.json(body)}',
    );

    final started = DateTime.now();
    final result = await callApi<Object>(
      request: () async {
        try {
          final response = await _dio.post<dynamic>(path, data: body);
          // The full answer — the network logger leaves response bodies out,
          // and the per-member results are exactly what needs checking.
          UploadLog.line(
            'Response: HTTP ${response.statusCode} after '
            '${DateTime.now().difference(started).inMilliseconds} ms\n'
            '${UploadLog.json(response.data)}',
          );
          return response;
        } on DioException catch (error) {
          UploadLog.line(
            'No response: ${error.type.name} — ${error.message ?? error.error}',
          );
          rethrow;
        }
      },
      parse: (data) => data,
    );

    return result.map(
      // The server's acknowledgement shape is unknown, so a success is taken to
      // mean the whole batch landed. Once the real response is documented, read
      // per-item results here instead — the return type already allows it.
      (_) => UploadReceipt(
        acceptedKeys: [for (final item in batch) item.idempotencyKey],
      ),
    );
  }
}
