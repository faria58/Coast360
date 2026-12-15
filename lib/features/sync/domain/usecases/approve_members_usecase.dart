import 'dart:convert';

import 'package:injectable/injectable.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/collection_dao.dart';
import '../../../../core/database/daos/sync_dao.dart';
import '../../../../core/database/tables/outbox_tables.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/resources/failure.dart';
import '../../../../core/services/working_date_service.dart';
import '../../../../core/utils/app_date.dart';
import '../../../member_entry/data/data_sources/remote/member_remote_data_source.dart';

class ApproveMembersResult {
  const ApproveMembersResult({
    this.approved = 0,
    this.failed = 0,
    this.remaining = 0,
    this.failure,
  });

  final int approved;
  final int failed;
  final int remaining;
  final Failure? failure;
}

/// Submits queued member registrations to the server via `POST member/add`.
@lazySingleton
class ApproveMembersUsecase {
  const ApproveMembersUsecase(
    this._dao,
    this._remote, {
    WorkingDateService? workingDate,
    SyncDao? syncDao,
  })  : _workingDate = workingDate,
        _syncDao = syncDao;

  final CollectionDao _dao;
  final MemberRemoteDataSource _remote;
  final WorkingDateService? _workingDate;
  final SyncDao? _syncDao;

  WorkingDateService? get _dateService =>
      _workingDate ??
      (getIt.isRegistered<WorkingDateService>()
          ? getIt<WorkingDateService>()
          : null);

  SyncDao? get _syncDaoInstance =>
      _syncDao ??
      (getIt.isRegistered<SyncDao>() ? getIt<SyncDao>() : null);

  static const int batchSize = 25;

  Future<ApproveMembersResult> call({int? entryId}) async {
    await _dao.recoverInterrupted();

    final List<OutboxRow> entries;
    if (entryId != null) {
      final single = await _dao.getOutboxEntry(entryId);
      if (single == null || single.type != OutboxType.memberEntry) {
        return const ApproveMembersResult();
      }
      entries = [single];
    } else {
      entries = await _dao.pendingMemberEntries(limit: batchSize);
    }

    if (entries.isEmpty) return const ApproveMembersResult();

    // The admission date should be the same as the transaction date.
    // Transaction date is what we receive from the server.
    DateTime? serverDate = _dateService?.serverTransactionDate;
    if (serverDate == null && _syncDaoInstance != null) {
      serverDate = await _syncDaoInstance!.getServerTransactionDate();
      if (serverDate != null && _dateService != null) {
        await _dateService!.setServerTransactionDate(serverDate);
      }
    }

    serverDate ??= _dateService?.serverTransactionDate ?? _dateService?.current;

    int approved = 0;
    int failed = 0;
    Failure? lastFailure;

    for (final row in entries) {
      await _dao.markInFlight([row.id]);

      final Map<String, dynamic> payload;
      try {
        final decoded = jsonDecode(row.payloadJson);
        if (decoded is! Map<String, dynamic>) {
          throw const FormatException('Payload is not a JSON object');
        }
        payload = Map<String, dynamic>.from(decoded);
      } catch (_) {
        failed++;
        await _dao.markFailed([row.id], 'Saved member data could not be read.');
        continue;
      }

      // Ensure admissionDate matches the server transaction date
      if (serverDate != null) {
        final formattedDate = AppDate.member(serverDate);
        payload['admissionDate'] = formattedDate;
      }
      payload.remove('transactionDate');

      payload['admissionFee'] ??= 10;
      payload['passbookFee'] ??= 10;
      payload['securitySavingTarget'] ??= 10;
      payload['volunteerSavingTarget'] ??= 10;
      payload['presentCountryId'] ??= 1;
      payload['permanentCountryId'] ??= 1;
      payload['isRenter'] ??= false;
      payload['memberOfOtherOrganization'] ??= false;
      payload['previouslyLoanReceiver'] ??= false;
      payload['relatedOtherProgram'] ??= false;

      await _dao.updateOutboxPayload(
        row.id,
        payloadJson: jsonEncode(payload),
        workingDate: serverDate,
      );

      final result = await _remote.approveMember(payload);
      await result.match(
        (failure) async {
          failed++;
          lastFailure = failure;
          if (failure.isRetryable) {
            await _dao.markRetryable([row.id], failure.message);
          } else {
            await _dao.markFailed([row.id], failure.message);
          }
        },
        (data) async {
          approved++;
          await _dao.markSynced([row.idempotencyKey]);
        },
      );

      // Stop batch if offline
      if (lastFailure?.isOffline ?? false) {
        break;
      }
    }

    final remaining = (await _dao.pendingMemberEntries()).length;
    return ApproveMembersResult(
      approved: approved,
      failed: failed,
      remaining: remaining,
      failure: lastFailure,
    );
  }
}
