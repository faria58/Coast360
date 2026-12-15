import 'dart:isolate';

import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../../core/network/api_call.dart';
import '../../../../../core/network/api_config.dart';
import '../../../../../core/resources/failure.dart';
import '../../models/export_models.dart';

/// `BulkProcess/Export` on port 802.
///
/// Deliberately exposed as **two methods, not one with an optional argument**,
/// because the same endpoint behaves as two different calls:
///
/// * without `registerId` it returns only `registers[]` — a discovery call
/// * with `registerId` it returns everything *except* `registers[]`
///
/// Collapsing them into one method invites treating a discovery response as a
/// full export, which would clear every register's local data on each sync.
@lazySingleton
class SyncRemoteDataSource {
  SyncRemoteDataSource(@Named(ApiConfig.dataClient) this._dio);

  final Dio _dio;

  /// Discovery: returns the full ExportModel for `BulkProcess/Export` without registerId.
  ///
  /// For accounts like Credit and Development Officer (CDO), `registers` may be null/empty,
  /// but lookup tables (`maritalStatus`, `gender`, `academicQualification`, `remarks`,
  /// `geolocations`, `occupation`) and `transactionDate` are returned.
  Future<Either<Failure, ExportModel>> fetchDiscovery() {
    return callApi<ExportModel>(
      request: () => _dio.get<dynamic>('BulkProcess/Export'),
      parse: (data) => Isolate.run(
        () => ExportModel.fromJson(data as Map<String, dynamic>),
      ),
    );
  }

  /// Discovery: which registers this officer can collect for.
  Future<Either<Failure, List<RegisterModel>>> fetchRegisters() async {
    final result = await fetchDiscovery();

    // A null `registers` is not an error. An account with no registers
    // assigned — a newly provisioned officer, or one whose branch has not been
    // set up — gets null here rather than an empty array, and the server still
    // answers 200. Reporting that as a server failure sends the officer to
    // retry something that will never succeed; it is an empty state, and the
    // UI says so in words they can act on.
    return result.map((export) => export.registers ?? const <RegisterModel>[]);
  }

  /// The full snapshot for one register (~664 KB, ~2s on a good connection).
  Future<Either<Failure, ExportModel>> fetchRegister(int registerId) {
    return callApi<ExportModel>(
      request: () => _dio.get<dynamic>(
        'BulkProcess/Export',
        queryParameters: {'registerId': registerId},
      ),
      parse: (data) => Isolate.run(
        () => ExportModel.fromJson(data as Map<String, dynamic>),
      ),
    );
  }
}
