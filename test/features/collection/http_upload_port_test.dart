import 'package:coast_mfi/core/demo/demo_backend.dart';
import 'package:coast_mfi/core/demo/demo_interceptor.dart';
import 'package:coast_mfi/core/resources/failure.dart';
import 'package:coast_mfi/features/collection/data/http_upload_port.dart';
import 'package:coast_mfi/features/collection/domain/entities/collection_payload.dart';
import 'package:coast_mfi/features/collection/domain/upload_port.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// The real upload adapter, against the demo backend — which answers in the
/// server's own envelope — so the request, the response handling and the
/// upload log are exercised without writing to COAST's production host.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Dio client({bool online = true}) =>
      Dio(
          BaseOptions(
            // Unresolvable: if anything got past the demo interceptor, it would fail.
            baseUrl: 'https://demo.invalid:802/api/v1/',
            validateStatus: (_) => true,
          ),
        )
        ..interceptors.add(
          DemoInterceptor(
            DemoBackend(latency: Duration.zero),
            isOnline: () async => online,
          ),
        );

  final item = UploadItem(
    idempotencyKey: 'key-1',
    payload: CollectionPayload(
      officeId: 93,
      groupId: 24,
      memberId: 514,
      transactionDate: DateTime(2026, 8, 3),
      compulsorySavingCollectionAmount: 100,
    ),
  );

  test('a batch the server accepts comes back as accepted', () async {
    final result = await HttpUploadPort(client()).submitCollections([item]);
    expect(result.getRight().toNullable()!.acceptedKeys, ['key-1']);
  });

  test('offline, the batch is a retryable failure', () async {
    final result = await HttpUploadPort(
      client(online: false),
    ).submitCollections([item]);
    final failure = result.getLeft().toNullable()!;
    expect(failure.kind, FailureKind.offline);
    expect(failure.isRetryable, isTrue);
  });
}
