import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../core/resources/failure.dart';
import '../../../core/utils/upload_log.dart';
import '../domain/upload_port.dart';

/// Stands in for the missing upload route during development.
///
/// Milestone 2's acceptance criterion is that queued work "syncs automatically
/// when reconnected". With every real upload path returning 404 that is
/// impossible to demonstrate, so this adapter accepts a batch and reports the
/// keys back — exercising the entire path from the officer tapping Save,
/// through the outbox, to the queue draining and the status chip turning green.
///
/// It deliberately does **not** validate the payload. The point is to prove the
/// offline machinery, not to assert a contract we know is unverified — a mock
/// that agreed with our own guess would only prove we are self-consistent.
@LazySingleton(as: UploadPort, env: ['dev'])
class MockUploadPort implements UploadPort {
  MockUploadPort();

  /// Everything it has been sent, so tests and manual checks can inspect what
  /// would have gone to the server.
  final List<UploadItem> received = [];

  /// Set in tests to exercise the retry path.
  Failure? failWith;

  @override
  Future<Either<Failure, UploadReceipt>> submitCollections(
    List<UploadItem> batch,
  ) async {
    // A visible pause, so the sync UI's in-flight state is actually observable
    // when demonstrating the loop by hand.
    await Future<void>.delayed(const Duration(milliseconds: 400));

    final failure = failWith;
    if (failure != null) {
      UploadLog.line('MOCK adapter — simulated failure: ${failure.message}');
      return left(failure);
    }

    UploadLog.line(
      'MOCK adapter — ${batch.length} item(s) accepted locally. '
      'NOTHING WAS SENT TO THE SERVER. Run with MOCK_UPLOAD=false to test the '
      'real upload.\n'
      'Would have sent:\n'
      '${UploadLog.json([for (final item in batch) item.payload.toJson()])}',
    );
    received.addAll(batch);
    return right(
      UploadReceipt(
        acceptedKeys: [for (final item in batch) item.idempotencyKey],
        message: 'Accepted by local mock',
      ),
    );
  }
}
