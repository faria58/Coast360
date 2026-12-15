import 'package:injectable/injectable.dart';

import '../../../../core/database/daos/lookup_dao.dart';
import '../../../../core/database/daos/sync_dao.dart';
import '../../../../core/resources/failure.dart';
import '../../../../core/services/working_date_service.dart';
import '../../../../core/utils/app_date.dart';
import '../../../member_entry/data/data_sources/remote/member_remote_data_source.dart';
import '../../data/data_sources/remote/sync_remote_data_source.dart';
import '../../data/models/export_models.dart';
import '../entities/sync_progress.dart';

/// Discovery: what the officer can collect against.
///
/// [call] runs the `BulkProcess/Export` **discovery** call (no `registerId`) and
/// stops there. It never downloads a register's data — that is a deliberate,
/// one-register-at-a-time action ([callForRegister]), so mapping an officer's
/// route does not silently pull ~664 KB per register over a rural connection.
///
/// The discovery response decides which of two kinds of account this is:
///
/// * **Managerial account** — a non-empty `registers[]`. The list is saved so
///   the Sync screen can offer each register for download; ids are not
///   contiguous (the live account returns 1, 2, 3, 4, **7**) and the name does
///   not encode the id (`registerId: 7` is "Reg-05"), so the list is always the
///   server's own and never a `1..n` range.
///
/// * **Field / CDO account** — `registers` is null or empty, but the same
///   response carries **all the officer's groups and members**. Those are saved
///   under the discovery register id (0); there is nothing to download per
///   register. An account with neither registers nor members is the genuine
///   empty state ([SyncProgress.noRegistersAssigned]).
///
/// Each register's own download ([callForRegister]) keeps two guards that exist
/// because of how the API behaves: an unknown id returns 200 with empty
/// collections (so emptiness never overwrites a good snapshot), and one
/// register's failure must not affect any other.
@lazySingleton
class PullSyncUsecase {
  const PullSyncUsecase(
    this._remote,
    this._dao,
    this._workingDate, {
    this.lookupDao,
    this.memberRemote,
  });

  final SyncRemoteDataSource _remote;
  final SyncDao _dao;
  final WorkingDateService _workingDate;
  final LookupDao? lookupDao;
  final MemberRemoteDataSource? memberRemote;

  /// Downloads a single register.
  ///
  /// The server has no delta or conditional-request support — no `since`
  /// parameter, no ETag — so every pull transfers the full ~664 KB snapshot for
  /// a register whether or not anything changed. On a rural connection that is
  /// the real cost, and the only way to reduce it is to fetch fewer registers.
  ///
  /// So an officer working one branch today can refresh just that register
  /// rather than pulling all five (~3.3 MB). The id is still validated against
  /// what the server listed, for the same reason the full pull does it.
  Stream<SyncProgress> callForRegister({
    required int registerId,
    required String registerName,
  }) async* {
    var state = RegisterSyncState(
      registerId: registerId,
      registerName: registerName,
      outcome: RegisterSyncOutcome.downloading,
    );
    yield SyncProgress(registers: [state]);

    state = await _download(state);
    yield SyncProgress(registers: [state], finished: true);
  }

  Stream<SyncProgress> call() async* {
    final discoveryResult = await _remote.fetchDiscovery();

    // Without the discovery answer there is nothing safe to request or record.
    if (discoveryResult.isLeft()) {
      final failure = discoveryResult.getLeft().toNullable()!;
      yield SyncProgress(
        registers: [
          RegisterSyncState(
            registerId: 0,
            registerName: '',
            outcome: RegisterSyncOutcome.failed,
            failure: failure,
          ),
        ],
        finished: true,
      );
      return;
    }

    final export = discoveryResult.getRight().toNullable()!;
    final registers = export.registers ?? const <RegisterModel>[];
    final memberCount = export.members?.length ?? 0;

    // Saves the lookup dropdowns, and — for a field/CDO account — every group
    // and member, all under the discovery register id.
    await _saveLookupsFromExport(export, saveDiscoveryMembers: registers.isEmpty);

    if (registers.isEmpty) {
      // No registers. That is either a field/CDO account (members arrived in
      // this same response) or an account with nothing provisioned at all.
      yield SyncProgress(
        finished: true,
        noRegistersAssigned: memberCount == 0,
        discoveredMembers: memberCount,
      );
      return;
    }

    await _dao.upsertRegisters(registers);

    final states = registers
        .map(
          (r) => RegisterSyncState(
            registerId: r.registerId,
            registerName: r.registerName,
          ),
        )
        .toList();

    yield SyncProgress(
      registers: states,
      finished: true,
      discoveredMembers: memberCount,
    );
  }

  /// Fetches one register and commits it, returning the outcome.
  ///
  /// Shared by the full pull and the single-register refresh so both apply the
  /// same guards — in particular the empty-result rule, which is what stops a
  /// mistyped or revoked register id from wiping a good local snapshot.
  Future<RegisterSyncState> _download(RegisterSyncState state) async {
    final result = await _remote.fetchRegister(state.registerId);

    return result.match(
      (failure) async =>
          state.copyWith(outcome: RegisterSyncOutcome.failed, failure: failure),
      (export) async {
        final groups = export.groups ?? const [];
        final members = export.members ?? const [];

        // Nothing at all came back. Do not overwrite what is already on the
        // device with emptiness — a good local snapshot is more use to an
        // officer than a confirmed-empty one, and this is what an unknown
        // registerId looks like.
        if (groups.isEmpty && members.isEmpty) {
          return state.copyWith(outcome: RegisterSyncOutcome.empty);
        }
        await _saveLookupsFromExport(export, saveDiscoveryMembers: false);

        try {
          await _dao.replaceRegisterData(
            registerId: state.registerId,
            export: export,
          );
          return state.copyWith(
            outcome: RegisterSyncOutcome.done,
            groupCount: groups.length,
            memberCount: members.length,
          );
        } catch (error, stackTrace) {
          return state.copyWith(
            outcome: RegisterSyncOutcome.failed,
            failure: Failure(
              message: 'Could not save this register to the device.',
              error: error,
              stackTrace: stackTrace,
            ),
          );
        }
      },
    );
  }

  Future<void> _saveLookupsFromExport(
    ExportModel export, {
    bool saveDiscoveryMembers = false,
  }) async {
    try {
      final backendDate = AppDate.tryParseAny(export.transactionDate);
      if (backendDate != null) {
        await _workingDate.setServerTransactionDate(backendDate);
        await _dao.updateServerTransactionDate(backendDate);
      }

      final dao = lookupDao;
      final hasLookups = (export.academicQualification != null && export.academicQualification!.isNotEmpty) ||
          (export.geolocations != null && export.geolocations!.isNotEmpty) ||
          (export.maritalStatus != null && export.maritalStatus!.isNotEmpty) ||
          (export.gender != null && export.gender!.isNotEmpty) ||
          (export.occupation != null && export.occupation!.isNotEmpty) ||
          (export.remarks != null && export.remarks!.isNotEmpty);
      if (dao != null && hasLookups) {
        await dao.saveFromExport(export);
      }

      if (saveDiscoveryMembers) {
        if (export.groups != null && export.groups!.isNotEmpty) {
          await _dao.upsertGroups(export.groups!);
        }
        if (export.members != null && export.members!.isNotEmpty) {
          await _dao.upsertMembers(export.members!);
        }
      }
      if ((export.components != null && export.components!.isNotEmpty) ||
          (export.purposes != null && export.purposes!.isNotEmpty)) {
        await _dao.upsertReferenceData(export);
      }
    } catch (_) {
      // Best-effort lookup save: failures must not interrupt sync.
    }
  }

}
