import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../../core/database/daos/sync_dao.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/network/api_config.dart';
import '../../../../../core/network/api_envelope.dart';
import '../../../../../core/resources/failure.dart';
import '../../../../../core/services/working_date_service.dart';
import '../../../../../core/utils/app_date.dart';
import '../../../../sync/data/data_sources/remote/sync_remote_data_source.dart';

/// Member endpoints under `api/v1/member` (port 802).
///
/// Member addition/approval: `POST member/add`.
///
/// Note: Dropdown lookups and geolocations come from `BulkProcess/Export`
/// (via `SyncRemoteDataSource` / `LookupDao`), not `member/getAllDropDownData`.
///
/// Requests are sent as **multipart FormData with exact wire field names**,
/// matching the server's `[FromForm]` DTO. As JSON the server refused every
/// field ("required"), as FormData it binds everything.
/// Values that are null simply vanish from the request; booleans ride as the
/// strings `true` / `false`.
///
/// Responses are read as `{statusCode, message, data}` envelopes. Success is
/// decided purely by `isSuccess`.
///
/// The payload map is built by `MemberEntryPayload.toJson` in the domain layer,
/// so the contract is not written twice.
@lazySingleton
class MemberRemoteDataSource {
  MemberRemoteDataSource(@Named(ApiConfig.memberClient) this._dio);

  final Dio _dio;

  /// Flip to false to silence the request/response dumps without removing
  /// them. Always off in release builds regardless of this value.
  static const bool _debugWire = true;

  /// The 93 expected wire keys matching the server's `POST member/add` contract.
  static const expectedWireKeys = <String>[
    'officeId',
    'groupId',
    'admissionDate',
    'memberName',
    'occupationId',
    'fatherName',
    'motherName',
    'maritalStatus',
    'spouseName',
    'gender',
    'dateOfBirth',
    'BirthYear',
    'age',
    'nationalId',
    'smartCard',
    'birthCertificate',
    'birthCertificateVerified',
    'tin',
    'otherIdType',
    'otherIdNumber',
    'contactNoOwn',
    'mobileNumber',
    'academicQualificationId',
    'memberRemarks',
    'noOfDependents',
    'memberImg',
    'memberImgPreview',
    'signatureImg',
    'signatureImgPreview',
    'nidFrontImg',
    'nidFrontImgPreview',
    'nidBackImg',
    'nidBackImgPreview',
    'authorizedEmployeeId',
    'ovalDate',
    'maximumMember',
    'currentMember',
    'admissionFee',
    'passbookFee',
    'applicationNo',
    'passbookNo',
    'verificationNote',
    'securitySavingTarget',
    'volunteerSavingTarget',
    'presentCountryId',
    'presentDivisionId',
    'presentDistrictId',
    'presentUpazilaId',
    'presentUnionId',
    'presentVillageId',
    'presentAddress',
    'permanentCountryId',
    'permanentDivisionId',
    'permanentDistrictId',
    'permanentUpazilaId',
    'permanentUnionId',
    'permanentVillageId',
    'permanentAddress',
    'isRenter',
    'referenceMemberId',
    'identifierName',
    'relationWithIdentifier',
    'totalFamilyMember',
    'totalChildren',
    'totalIncome',
    'incomeType',
    'incomeAmt',
    'initialSavingAmountCompulsury',
    'residentialHouseArea',
    'arableLandArea',
    'latitude',
    'longitude',
    'memberOfOtherOrganization',
    'previouslyLoanReceiver',
    'relatedOtherProgram',
    'groupName',
    'authorizedEmployeeName',
    'referenceMemberName',
    'occupationLabel',
    'academicQualification',
    'maritalStatusLabel',
    'genderLabel',
    'presentCountryName',
    'presentDivisionName',
    'presentDistrictName',
    'presentUpazilaName',
    'presentUnionName',
    'presentVillageName',
    'permanentCountryName',
    'permanentDivisionName',
    'permanentDistrictName',
    'permanentUpazilaName',
    'permanentUnionName',
    'permanentVillageName',
  ];


  static const _keyAliases = <String, String>{
    'birthYear': 'BirthYear',
    'officeId': 'OfficeId',
    'memberImg': 'MemberImg',
    'signatureImg': 'SignatureImg',
    'nidFrontImg': 'NidFrontImg',
    'nidBackImg': 'NidBackImg',
  };

  static const _fileFields = <String>{
    'MemberImg',
    'SignatureImg',
    'NidFrontImg',
    'NidBackImg',
    'memberImg',
    'signatureImg',
    'nidFrontImg',
    'nidBackImg',
  };

  /// Adds a member via `POST member/add`.
  ///
  /// The server refuses a member whose `admissionDate` is not its current
  /// transaction date (`406 Transaction date not match.`). The date baked into
  /// the payload can be stale — it is read from a locally stored copy when the
  /// member is queued, and the queue can be replayed days later. So on exactly
  /// that refusal this re-reads the date from the server, re-stamps the payload
  /// and retries **once**.
  Future<Either<Failure, Map<String, dynamic>>> addMember(
      Map<String, dynamic> payload,
      ) async {
    final first = await _sendAdd(payload);
    if (!_isTransactionDateMismatch(first)) return first;

    final fresh = await _refreshTransactionDate();
    if (fresh == null) return first;

    final freshText = AppDate.member(fresh);
    if (payload['admissionDate'] == freshText) {
      // The server's own date is what we already sent; retrying cannot help.
      if (kDebugMode && _debugWire) {
        debugPrint('⚠ 406 but server date ($freshText) equals the one sent. '
            'The mismatch is not this field alone: check groupId / '
            'authorizedEmployeeId against the officer\'s branch.');
      }
      return first;
    }

    if (kDebugMode && _debugWire) {
      debugPrint('↻ Retrying with server transaction date $freshText '
          '(was ${payload['admissionDate']})');
    }
    final restamped = Map<String, dynamic>.from(payload)
      ..['admissionDate'] = freshText;
    if (restamped.containsKey('transactionDate')) {
      restamped['transactionDate'] = freshText;
    }
    final age = _ageOn(payload['dateOfBirth'], fresh);
    if (age != null) restamped['age'] = age;
    return _sendAdd(restamped);
  }

  Future<Either<Failure, Map<String, dynamic>>> _sendAdd(
      Map<String, dynamic> payload,
      ) async {
    final form = await _buildFormData(payload);
    _debugDumpRequest('member/add', payload, form);
    return _postEnvelope(
      'member/add',
      form,
          (data) => data is Map<String, dynamic>
          ? data
          : const <String, dynamic>{},
    );
  }

  static bool _isTransactionDateMismatch<T>(Either<Failure, T> result) =>
      result.fold(
            (failure) => failure.message
            .toLowerCase()
            .contains('transaction date not match'),
            (_) => false,
      );

  /// Asks the server for its current transaction date and stores it where the
  /// rest of the app reads it. Null when offline or the server sends none.
  Future<DateTime?> _refreshTransactionDate() async {
    if (!getIt.isRegistered<SyncRemoteDataSource>()) return null;
    try {
      final result = await getIt<SyncRemoteDataSource>().fetchDiscovery();
      final export = result.getRight().toNullable();
      if (export == null) return null;
      final date = AppDate.tryParseAny(export.transactionDate);
      if (date == null) return null;

      if (getIt.isRegistered<WorkingDateService>()) {
        await getIt<WorkingDateService>().setServerTransactionDate(date);
      }
      if (getIt.isRegistered<SyncDao>()) {
        await getIt<SyncDao>().updateServerTransactionDate(date);
      }
      return date;
    } catch (_) {
      return null;
    }
  }

  /// Whole years between a `yyyy-MM-dd` date of birth and [on].
  static int? _ageOn(Object? dateOfBirth, DateTime on) {
    final dob = dateOfBirth is String ? DateTime.tryParse(dateOfBirth) : null;
    if (dob == null) return null;
    var age = on.year - dob.year;
    if (on.month < dob.month || (on.month == dob.month && on.day < dob.day)) {
      age--;
    }
    return age;
  }

  /// Submits member for approval/addition via `POST member/add`.
  Future<Either<Failure, Map<String, dynamic>>> approveMember(
      Map<String, dynamic> payload,
      ) =>
      addMember(payload);

  /// Converts the payload map into multipart FormData: contract field names,
  /// nulls omitted, local image paths attached as files. A file that cannot be
  /// opened is skipped rather than failing the whole request.
  Future<FormData> _buildFormData(Map<String, dynamic> payload) async {
    final fields = <String, dynamic>{};
    final fileJobs = <(String, String)>[];

    payload.forEach((rawKey, value) {
      final key = _keyAliases[rawKey] ?? rawKey;
      if (value == null) return;
      if (_fileFields.contains(key) && value is String && value.isNotEmpty) {
        fileJobs.add((key, rawKey));
        return;
      }
      fields[key] = _asFormString(value);
    });

    for (final (field, sourceKey) in fileJobs) {
      final path = payload[sourceKey] as String? ?? '';
      try {
        fields[field] = await MultipartFile.fromFile(path);
      } catch (error) {
        fields.remove(field);
        if (kDebugMode && _debugWire) {
          debugPrint('⚠ File skipped: $field ($path) → $error');
        }
      }
    }

    return FormData.fromMap(fields);
  }

  Future<Either<Failure, T>> _postEnvelope<T>(
      String path,
      FormData form,
      T Function(Object? data) onSuccess,
      ) async {
    try {
      final response = await _dio.post<dynamic>(path, data: form);
      _debugDumpResponse(path, response.statusCode, response.data);
      return _decodeEnvelope(response.data, response.statusCode ?? 0, onSuccess);
    } on DioException catch (error, stackTrace) {
      if (kDebugMode && _debugWire) {
        debugPrint(
          '← $path DioException ${error.type} '
              '${error.response?.statusCode} ${error.response?.data}',
          wrapWidth: 1024,
        );
      }
      return left(Failure.fromDio(error, stackTrace));
    } catch (error, stackTrace) {
      return left(Failure(error: error, stackTrace: stackTrace));
    }
  }

  /// Debug only: prints exactly what goes on the wire (after key normalization,
  /// null removal, bool-to-string, and file attachment).
  void _debugDumpRequest(
      String path,
      Map<String, dynamic> payload,
      FormData form,
      ) {
    if (!kDebugMode || !_debugWire) return;

    final buf = StringBuffer('\n──── POST $path ────\n');

    final unmapped = payload.keys.where((k) => !expectedWireKeys.contains(k));
    if (unmapped.isNotEmpty) {
      buf.writeln('⚠ UNEXPECTED KEYS: ${unmapped.join(', ')}');
    }

    final omitted =
    payload.entries.where((e) => e.value == null).map((e) => e.key);
    buf.writeln('Omitted (null): ${omitted.join(', ')}');

    // File fields that had a path but did not make it into form.files.
    final sentFiles = form.files.map((f) => f.key).toSet();
    final lostFiles = _fileFields
        .where((k) {
      final v = payload[k];
      return v is String &&
          v.isNotEmpty &&
          !sentFiles.contains(k);
    })
        .toList();
    if (lostFiles.isNotEmpty) {
      buf.writeln('⚠ FILES NOT ATTACHED: ${lostFiles.join(', ')}');
    }

    buf.writeln('── fields (${form.fields.length}) ──');
    for (final f in form.fields) {
      buf.writeln('${f.key} = ${f.value}');
    }

    buf.writeln('── files (${form.files.length}) ──');
    for (final f in form.files) {
      buf.writeln('${f.key} = ${f.value.filename} '
          '(${f.value.length} bytes, ${f.value.contentType})');
    }
    buf.writeln('─────────────────────');

    debugPrint(buf.toString(), wrapWidth: 1024);
  }

  /// Debug only: the member client lets every status through
  /// (`validateStatus: true`), so validation errors (problem+json) show up
  /// here rather than as exceptions.
  void _debugDumpResponse(String path, int? status, Object? body) {
    if (!kDebugMode || !_debugWire) return;
    debugPrint('← $path $status\n$body', wrapWidth: 1024);
  }

  /// Shared envelope handling for GET and POST. An API-shaped body
  /// (`{statusCode, …}`) is trusted wholly on its inner status; anything else
  /// falls back to HTTP status with 401/403 read as an expired session.
  Either<Failure, T> _decodeEnvelope<T>(
      Object? body,
      int status,
      T Function(Object? data) onSuccess,
      ) {
    if (body is Map<String, dynamic> && body.containsKey('statusCode')) {
      final envelope = ApiEnvelope.fromJson<Object?>(body, (data) => data);
      if (!envelope.isSuccess) return left(Failure.fromEnvelope(envelope));
      return right(onSuccess(envelope.data));
    }
    // A validation/business rejection arrives as ASP.NET problem+json. The
    // member client lets every status through (`validateStatus: true`), so it
    // lands here rather than in Dio's exception path — surface the real fields
    // instead of a generic "unexpected response".
    if (body is Map<String, dynamic>) {
      final problem = Failure.problemMessage(body);
      if (problem != null) {
        return left(
          Failure(
            message: problem,
            kind: status == 401 || status == 403
                ? FailureKind.unauthorised
                : FailureKind.server,
          ),
        );
      }
    }
    if (status >= 200 && status < 300) return right(onSuccess(body));
    return left(
      Failure(
        message: 'The server returned an unexpected response ($status).',
        kind: status == 401 || status == 403
            ? FailureKind.unauthorised
            : FailureKind.server,
      ),
    );
  }

  static String _asFormString(Object value) {
    if (value is bool) return value ? 'true' : 'false';
    return value.toString();
  }
}