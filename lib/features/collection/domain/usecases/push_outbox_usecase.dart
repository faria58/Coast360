import 'dart:convert';

import 'package:injectable/injectable.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/collection_dao.dart';
import '../../../../core/resources/failure.dart';
import '../../../../core/utils/upload_log.dart';
import '../entities/collection_payload.dart';
import '../upload_port.dart';

class PushResult {
  const PushResult({this.sent = 0, this.remaining = 0, this.failure});

  final int sent;
  final int remaining;
  final Failure? failure;

  bool get isBlockedByMissingRoute => failure?.kind == FailureKind.routeMissing;
}

/// Drains the outbox to the server.
///
/// Three behaviours worth being explicit about:
///
/// * **Retryable failures keep their entries queued.** Being offline, or the
///   route still being absent, must not consume the officer's work. Only a
///   definite server rejection parks an entry as failed.
/// * **Only the keys the server acknowledged are marked synced**, so a batch
///   that half-lands does not mark the rest as delivered.
/// * **Interrupted entries are recovered first.** An entry left `inFlight` by a
///   crash may or may not have reached the server; it is retried under its
///   original idempotency key rather than being assumed either way.
@lazySingleton
class PushOutboxUsecase {
  const PushOutboxUsecase(this._dao, this._port);

  final CollectionDao _dao;
  final UploadPort _port;

  static const int batchSize = 25;

  Future<PushResult> call() async {
    final recovered = await _dao.recoverInterrupted();
    if (recovered > 0) {
      UploadLog.line(
        '$recovered entr${recovered == 1 ? 'y' : 'ies'} left mid-upload by a '
        'crash returned to the queue (same idempotency keys).',
      );
    }

    final pending = await _dao.pendingEntries(limit: batchSize);
    if (pending.isEmpty) {
      UploadLog.line('Push: nothing waiting to upload.');
      return const PushResult();
    }
    UploadLog.line(
      'Push: ${pending.length} collection(s) waiting, adapter '
      '${_port.runtimeType}.',
    );

    final items = <UploadItem>[];
    final undecodable = <int>[];

    for (final row in pending) {
      final payload = _decode(row);
      if (payload == null) {
        // A payload that cannot be read will never succeed, so retrying it
        // forever would block the queue behind it.
        undecodable.add(row.id);
        continue;
      }
      items.add(
        UploadItem(idempotencyKey: row.idempotencyKey, payload: payload),
      );
    }

    if (undecodable.isNotEmpty) {
      UploadLog.line(
        'Unreadable queued data, marked failed: outbox $undecodable',
      );
      await _dao.markFailed(undecodable, 'Saved data could not be read.');
    }
    if (items.isEmpty) {
      return PushResult(remaining: (await _dao.pendingEntries()).length);
    }

    final sending = pending
        .where(
          (row) => items.any((i) => i.idempotencyKey == row.idempotencyKey),
        )
        .map((row) => row.id)
        .toList();
    await _dao.markInFlight(sending);
    for (final row in pending.where((r) => sending.contains(r.id))) {
      final item = items.firstWhere(
        (i) => i.idempotencyKey == row.idempotencyKey,
      );
      UploadLog.line(
        '  sending outbox ${row.id}: member ${item.payload.memberId}, '
        'total ${item.payload.total}, key ${row.idempotencyKey.substring(0, 8)}…',
      );
    }

    final result = await _port.submitCollections(items);

    return result.match(
      (failure) async {
        UploadLog.line(
          'Push FAILED (${failure.kind.name}): ${failure.message}. '
          '${failure.isRetryable ? 'Kept in the queue to retry.' : 'Marked failed — will not retry.'}',
        );
        if (failure.isRetryable) {
          await _dao.markRetryable(sending, failure.message);
        } else {
          await _dao.markFailed(sending, failure.message);
        }
        return PushResult(
          remaining: (await _dao.pendingEntries()).length,
          failure: failure,
        );
      },
      (receipt) async {
        UploadLog.line(
          'Push OK: ${receipt.acceptedKeys.length} of ${sending.length} '
          'marked uploaded.${receipt.message.isEmpty ? '' : ' (${receipt.message})'}',
        );
        await _dao.markSynced(receipt.acceptedKeys);

        // Anything the server did not acknowledge goes back to pending rather
        // than being quietly dropped.
        final unacknowledged = sending.where((id) {
          final row = pending.firstWhere((r) => r.id == id);
          return !receipt.acceptedKeys.contains(row.idempotencyKey);
        }).toList();

        if (unacknowledged.isNotEmpty) {
          UploadLog.line(
            '${unacknowledged.length} not acknowledged — back in the queue: '
            'outbox $unacknowledged',
          );
          await _dao.markRetryable(
            unacknowledged,
            // Domain layer, so this string has no BuildContext to localise
            // against. It is stored as the entry's lastError and shown in the
            // queue; when the vendor defines per-item results (blocker 7) this
            // becomes a reason code that the UI can translate properly.
            'Not acknowledged by the server.',
          );
        }

        return PushResult(
          sent: receipt.acceptedKeys.length,
          remaining: (await _dao.pendingEntries()).length,
        );
      },
    );
  }

  CollectionPayload? _decode(OutboxRow row) {
    try {
      return CollectionPayload.fromJson(
        jsonDecode(row.payloadJson) as Map<String, dynamic>,
        transactionDate: row.workingDate,
      );
    } catch (_) {
      return null;
    }
  }
}
