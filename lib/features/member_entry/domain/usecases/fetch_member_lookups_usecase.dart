import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/database/daos/lookup_dao.dart';
import '../../../../core/database/daos/sync_dao.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/resources/failure.dart';
import '../../../../core/services/working_date_service.dart';
import '../../../../core/utils/app_date.dart';
import '../../../sync/data/data_sources/remote/sync_remote_data_source.dart';
import '../../data/models/member_dropdowns.dart';

/// Loads the lookup tables and geo cascade from the local database.
/// If local database has not been populated yet, falls back to remote discovery.
@injectable
class FetchMemberLookupsUsecase {
  FetchMemberLookupsUsecase(this._lookupDao)
      : _syncRemote = null,
        _syncDao = null,
        _workingDate = null;

  @visibleForTesting
  FetchMemberLookupsUsecase.withRemote(
    this._lookupDao, {
    SyncRemoteDataSource? syncRemote,
    SyncDao? syncDao,
    WorkingDateService? workingDate,
  })  : _syncRemote = syncRemote,
        _syncDao = syncDao,
        _workingDate = workingDate;

  final LookupDao _lookupDao;
  final SyncRemoteDataSource? _syncRemote;
  final SyncDao? _syncDao;
  final WorkingDateService? _workingDate;

  SyncRemoteDataSource? get _remote =>
      _syncRemote ??
      (getIt.isRegistered<SyncRemoteDataSource>()
          ? getIt<SyncRemoteDataSource>()
          : null);

  SyncDao? get _dao =>
      _syncDao ??
      (getIt.isRegistered<SyncDao>() ? getIt<SyncDao>() : null);

  WorkingDateService? get _dateService =>
      _workingDate ??
      (getIt.isRegistered<WorkingDateService>()
          ? getIt<WorkingDateService>()
          : null);

  /// The static lookup tables and any defaults from the local database.
  Future<Either<Failure, MemberDropdownData>> call() async {
    if (_dateService?.serverTransactionDate == null && _dao != null) {
      final storedServerDate = await _dao!.getServerTransactionDate();
      if (storedServerDate != null && _dateService != null) {
        await _dateService!.setServerTransactionDate(storedServerDate);
      }
    }

    final cached = await _lookupDao.getDropdownData();
    final hasMembers = _dao != null && (await _dao!.allMembers()).isNotEmpty;
    if (cached != null && cached.categories.isNotEmpty && hasMembers) {
      return right(cached);
    }

    final remote = _remote;
    if (remote != null) {
      try {
        final discoveryResult = await remote.fetchDiscovery();
        final export = discoveryResult.getRight().toNullable();
        if (export != null) {
          final backendDate = AppDate.tryParseAny(export.transactionDate);
          if (backendDate != null && _dateService != null) {
            await _dateService!.setServerTransactionDate(backendDate);
          }
          if (backendDate != null && _dao != null) {
            await _dao!.updateServerTransactionDate(backendDate);
          }
          if (export.groups != null &&
              export.groups!.isNotEmpty &&
              _dao != null) {
            await _dao!.upsertGroups(export.groups!);
          }
          if (export.members != null &&
              export.members!.isNotEmpty &&
              _dao != null) {
            await _dao!.upsertMembers(export.members!);
          }
          if (((export.components != null && export.components!.isNotEmpty) ||
                  (export.purposes != null && export.purposes!.isNotEmpty)) &&
              _dao != null) {
            await _dao!.upsertReferenceData(export);
          }
          final saved = await _lookupDao.saveFromExport(export);
          return right(saved);
        }
      } catch (_) {
        // Fall back to cached if remote discovery fails.
      }
    }

    return right(cached ?? const MemberDropdownData());
  }

  /// The children of one location level's parent from the local database.
  Future<List<MemberDropdownOption>> childrenOf(int parentId) async {
    return _lookupDao.getGeoChildren(parentId);
  }
}
