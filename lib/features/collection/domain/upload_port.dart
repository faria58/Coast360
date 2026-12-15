import 'package:fpdart/fpdart.dart';

import '../../../core/resources/failure.dart';
import 'entities/collection_payload.dart';

/// What the server said about a batch.
class UploadReceipt {
  const UploadReceipt({required this.acceptedKeys, this.message = ''});

  /// Idempotency keys the server accepted. Only these are marked synced, so a
  /// partially-accepted batch does not silently mark everything done.
  final List<String> acceptedKeys;
  final String message;
}

/// One entry, paired with the key that makes retrying it safe.
class UploadItem {
  const UploadItem({required this.idempotencyKey, required this.payload});

  final String idempotencyKey;
  final CollectionPayload payload;
}

/// The seam between recorded work and the server.
///
/// This exists because the upload route does not: `/collection/bulk`,
/// `/collection/single` and the live-collection path all return 404 as of
/// 07 Sep 2026, and the payload contract is transcribed from a written spec
/// that has never been validated against a running endpoint.
///
/// Putting every write behind one interface means the collection screens, the
/// outbox and the sync engine are all finished and testable now, and adopting
/// the real endpoint later changes an adapter rather than the feature.
abstract interface class UploadPort {
  /// Sends a batch. Returning which keys were accepted — rather than a plain
  /// success/failure — lets the queue advance partially, which matters on a
  /// connection that drops mid-batch.
  Future<Either<Failure, UploadReceipt>> submitCollections(
    List<UploadItem> batch,
  );
}
