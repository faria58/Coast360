// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:bd_nid_ocr/bd_nid_ocr.dart' as _i649;
import 'package:connectivity_plus/connectivity_plus.dart' as _i895;
import 'package:dio/dio.dart' as _i361;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

import '../../features/authentication/data/auth_module.dart' as _i854;
import '../../features/authentication/data/data_sources/remote/auth_remote_data_source.dart'
    as _i36;
import '../../features/authentication/data/repositories/auth_repository_impl.dart'
    as _i317;
import '../../features/authentication/domain/repositories/auth_repository.dart'
    as _i742;
import '../../features/authentication/domain/usecases/login_usecase.dart'
    as _i995;
import '../../features/authentication/presentation/cubit/auth_cubit.dart'
    as _i678;
import '../../features/collection/data/http_upload_port.dart' as _i492;
import '../../features/collection/data/mock_upload_port.dart' as _i937;
import '../../features/collection/domain/upload_port.dart' as _i217;
import '../../features/collection/domain/usecases/push_outbox_usecase.dart'
    as _i432;
import '../../features/collection/presentation/cubit/collection_sheet_cubit.dart'
    as _i130;
import '../../features/loan_proposal/presentation/cubit/loan_proposal_cubit.dart'
    as _i406;
import '../../features/member_entry/data/data_sources/remote/member_remote_data_source.dart'
    as _i41;
import '../../features/member_entry/data/services/bd_nid_ocr_service.dart'
    as _i244;
import '../../features/member_entry/domain/services/nid_ocr_service.dart'
    as _i934;
import '../../features/member_entry/domain/usecases/fetch_member_lookups_usecase.dart'
    as _i644;
import '../../features/member_entry/domain/usecases/submit_member_usecase.dart'
    as _i301;
import '../../features/sync/data/data_sources/remote/sync_remote_data_source.dart'
    as _i613;
import '../../features/sync/domain/usecases/approve_members_usecase.dart'
    as _i704;
import '../../features/sync/domain/usecases/edit_queued_entry_usecase.dart'
    as _i857;
import '../../features/sync/domain/usecases/pull_sync_usecase.dart' as _i341;
import '../../features/sync/presentation/cubit/sync_cubit.dart' as _i843;
import '../database/app_database.dart' as _i982;
import '../database/daos/collection_dao.dart' as _i363;
import '../database/daos/lookup_dao.dart' as _i381;
import '../database/daos/submission_dao.dart' as _i479;
import '../database/daos/sync_dao.dart' as _i506;
import '../network/session_renewer.dart' as _i499;
import '../network/token_store.dart' as _i284;
import '../services/connectivity_service.dart' as _i47;
import '../services/locale_service.dart' as _i729;
import '../services/working_date_service.dart' as _i368;
import 'app_module.dart' as _i460;
import 'network_module.dart' as _i567;

const String _dev = 'dev';
const String _prod = 'prod';

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final appModule = _$AppModule();
    final networkModule = _$NetworkModule();
    final connectivityModule = _$ConnectivityModule();
    final authModule = _$AuthModule();
    gh.lazySingleton<_i982.AppDatabase>(() => _i982.AppDatabase());
    await gh.lazySingletonAsync<_i460.SharedPreferences>(
      () => appModule.preferences,
      preResolve: true,
    );
    gh.lazySingleton<_i558.FlutterSecureStorage>(
      () => networkModule.secureStorage,
    );
    gh.lazySingleton<_i895.Connectivity>(() => connectivityModule.connectivity);
    gh.factory<_i934.NidOcrService>(
      () => _i244.BdNidOcrService(parser: gh<_i649.NidScanParser>()),
    );
    gh.lazySingleton<_i361.Dio>(
      () => networkModule.authDio(),
      instanceName: 'authClient',
    );
    gh.lazySingleton<_i284.TokenStore>(
      () => _i284.TokenStore(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i729.LocaleService>(
      () => _i729.LocaleService(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i368.WorkingDateService>(
      () => _i368.WorkingDateService(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i217.UploadPort>(
      () => _i937.MockUploadPort(),
      registerFor: {_dev},
    );
    gh.lazySingleton<_i47.ConnectivityService>(
      () => _i47.ConnectivityService(gh<_i895.Connectivity>()),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i363.CollectionDao>(
      () => _i363.CollectionDao(gh<_i982.AppDatabase>()),
    );
    gh.lazySingleton<_i381.LookupDao>(
      () => _i381.LookupDao(gh<_i982.AppDatabase>()),
    );
    gh.lazySingleton<_i479.SubmissionDao>(
      () => _i479.SubmissionDao(gh<_i982.AppDatabase>()),
    );
    gh.lazySingleton<_i506.SyncDao>(
      () => _i506.SyncDao(gh<_i982.AppDatabase>()),
    );
    gh.factory<_i857.EditQueuedEntryUsecase>(
      () => _i857.EditQueuedEntryUsecase(
        gh<_i363.CollectionDao>(),
        gh<_i479.SubmissionDao>(),
        gh<_i506.SyncDao>(),
      ),
    );
    gh.lazySingleton<_i36.AuthRemoteDataSource>(
      () =>
          _i36.AuthRemoteDataSource(gh<_i361.Dio>(instanceName: 'authClient')),
    );
    gh.factory<_i130.CollectionSheetCubit>(
      () => _i130.CollectionSheetCubit(
        gh<_i506.SyncDao>(),
        gh<_i363.CollectionDao>(),
        gh<_i368.WorkingDateService>(),
      ),
    );
    gh.lazySingleton<_i301.SubmitMemberUsecase>(
      () => _i301.SubmitMemberUsecase(
        gh<_i479.SubmissionDao>(),
        gh<_i368.WorkingDateService>(),
      ),
    );
    gh.factory<_i644.FetchMemberLookupsUsecase>(
      () => _i644.FetchMemberLookupsUsecase(gh<_i381.LookupDao>()),
    );
    gh.lazySingleton<_i317.AuthRepositoryImpl>(
      () => authModule.authRepositoryImpl(
        gh<_i36.AuthRemoteDataSource>(),
        gh<_i284.TokenStore>(),
        gh<_i460.SharedPreferences>(),
        gh<_i368.WorkingDateService>(),
        gh<_i982.AppDatabase>(),
      ),
    );
    gh.factory<_i406.LoanProposalCubit>(
      () => _i406.LoanProposalCubit(
        gh<_i506.SyncDao>(),
        gh<_i479.SubmissionDao>(),
        gh<_i368.WorkingDateService>(),
      ),
    );
    gh.lazySingleton<_i742.AuthRepository>(
      () => authModule.authRepository(gh<_i317.AuthRepositoryImpl>()),
    );
    gh.lazySingleton<_i499.SessionRenewer>(
      () => authModule.sessionRenewer(gh<_i317.AuthRepositoryImpl>()),
    );
    gh.lazySingleton<_i995.LoginUsecase>(
      () => _i995.LoginUsecase(gh<_i742.AuthRepository>()),
    );
    gh.lazySingleton<_i361.Dio>(
      () => networkModule.memberDio(
        gh<_i284.TokenStore>(),
        gh<_i499.SessionRenewer>(),
      ),
      instanceName: 'memberClient',
    );
    gh.lazySingleton<_i361.Dio>(
      () => networkModule.dataDio(
        gh<_i284.TokenStore>(),
        gh<_i499.SessionRenewer>(),
      ),
      instanceName: 'dataClient',
    );
    gh.lazySingleton<_i217.UploadPort>(
      () => _i492.HttpUploadPort(gh<_i361.Dio>(instanceName: 'dataClient')),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i678.AuthCubit>(
      () =>
          _i678.AuthCubit(gh<_i995.LoginUsecase>(), gh<_i742.AuthRepository>()),
    );
    gh.lazySingleton<_i41.MemberRemoteDataSource>(
      () => _i41.MemberRemoteDataSource(
        gh<_i361.Dio>(instanceName: 'memberClient'),
      ),
    );
    gh.lazySingleton<_i613.SyncRemoteDataSource>(
      () =>
          _i613.SyncRemoteDataSource(gh<_i361.Dio>(instanceName: 'dataClient')),
    );
    gh.lazySingleton<_i432.PushOutboxUsecase>(
      () => _i432.PushOutboxUsecase(
        gh<_i363.CollectionDao>(),
        gh<_i217.UploadPort>(),
      ),
    );
    gh.lazySingleton<_i704.ApproveMembersUsecase>(
      () => _i704.ApproveMembersUsecase(
        gh<_i363.CollectionDao>(),
        gh<_i41.MemberRemoteDataSource>(),
        workingDate: gh<_i368.WorkingDateService>(),
        syncDao: gh<_i506.SyncDao>(),
      ),
    );
    gh.lazySingleton<_i341.PullSyncUsecase>(
      () => _i341.PullSyncUsecase(
        gh<_i613.SyncRemoteDataSource>(),
        gh<_i506.SyncDao>(),
        gh<_i368.WorkingDateService>(),
        lookupDao: gh<_i381.LookupDao>(),
        memberRemote: gh<_i41.MemberRemoteDataSource>(),
      ),
    );
    gh.factory<_i843.SyncCubit>(
      () => _i843.SyncCubit(
        gh<_i341.PullSyncUsecase>(),
        gh<_i432.PushOutboxUsecase>(),
        gh<_i704.ApproveMembersUsecase>(),
        gh<_i506.SyncDao>(),
        gh<_i363.CollectionDao>(),
        gh<_i47.ConnectivityService>(),
        gh<_i857.EditQueuedEntryUsecase>(),
      ),
    );
    return this;
  }
}

class _$AppModule extends _i460.AppModule {}

class _$NetworkModule extends _i567.NetworkModule {}

class _$ConnectivityModule extends _i47.ConnectivityModule {}

class _$AuthModule extends _i854.AuthModule {}
