import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/network/lenient_json.dart';

part 'export_models.freezed.dart';
part 'export_models.g.dart';

/// Reads [key] as the live server spells it (camelCase) or as the vendor spec
/// does (PascalCase: `Target`, `RealizableAmount`). The live value wins.
Object? readEitherCase(Map<dynamic, dynamic> json, String key) =>
    json[key] ?? json['${key[0].toUpperCase()}${key.substring(1)}'];

/// `generalSaving` live, `generalSavings` in the vendor spec.
Object? readGeneralSaving(Map<dynamic, dynamic> json, String key) =>
    json[key] ?? json['${key}s'];

/// Models for `BulkProcess/Export`.
///
/// Field names and nullability were taken from a live capture on 07 Sep 2026
/// (`test/fixtures/export_register_1.json`), not from the written spec. Where
/// the two disagree, the capture wins and the difference is noted.

/// The `data` object. Two different calls return this same shape:
///
/// * without `registerId` — only [registers] is populated, everything else null
/// * with `registerId` — everything except [registers] is populated
///
/// That asymmetry is why every collection field is nullable here, and why the
/// repository exposes two distinct methods rather than one.
@freezed
abstract class ExportModel with _$ExportModel {
  const factory ExportModel({
    String? transactionDate,
    List<RegisterModel>? registers,
    List<ComponentModel>? components,
    List<PurposeModel>? purposes,
    List<GroupModel>? groups,
    List<ExportMemberModel>? members,
    List<GeoLocationModel>? geolocations,
    List<Map<String, dynamic>>? occupation,
    List<Map<String, dynamic>>? maritalStatus,
    List<Map<String, dynamic>>? gender,
    List<Map<String, dynamic>>? academicQualification,
    List<Map<String, dynamic>>? remarks,
  }) = _ExportModel;

  factory ExportModel.fromJson(Map<String, dynamic> json) =>
      _$ExportModelFromJson(json);
}

@freezed
abstract class GeoLocationModel with _$GeoLocationModel {
  const factory GeoLocationModel({
    required int geoLocationId,
    @Default(0) int geoLocationType,
    @Default('') String geoLocationCode,
    @Default('') String geoLocationName,
    int? parentId,
    @Default(true) bool isActive,
  }) = _GeoLocationModel;

  factory GeoLocationModel.fromJson(Map<String, dynamic> json) =>
      _$GeoLocationModelFromJson(json);
}

@freezed
abstract class RegisterModel with _$RegisterModel {
  const factory RegisterModel({
    required int registerId,

    /// Note: the name does **not** encode the id. The live account returns
    /// `registerId: 7` named "Reg-05", so neither can be derived from the other.
    @Default('') String registerName,
  }) = _RegisterModel;

  factory RegisterModel.fromJson(Map<String, dynamic> json) =>
      _$RegisterModelFromJson(json);
}

/// A loan product.
@freezed
abstract class ComponentModel with _$ComponentModel {
  const factory ComponentModel({
    required int componentId,
    @Default('') String componentName,

    /// Observed: W (weekly), M (monthly), B, S.
    String? paymentFrequency,

    /// The band the loan proposal form validates the requested amount against.
    /// Both are populated for every component in the live data.
    @LenientDouble() double? minimumLimit,
    @LenientDouble() double? maximumLimit,

    /// Observed: G (group), P (personal).
    String? loanType,
  }) = _ComponentModel;

  factory ComponentModel.fromJson(Map<String, dynamic> json) =>
      _$ComponentModelFromJson(json);
}

@freezed
abstract class PurposeModel with _$PurposeModel {
  const factory PurposeModel({
    required int purposeId,
    @Default('') String purposeName,
  }) = _PurposeModel;

  factory PurposeModel.fromJson(Map<String, dynamic> json) =>
      _$PurposeModelFromJson(json);
}

@freezed
abstract class GroupModel with _$GroupModel {
  const factory GroupModel({
    @LenientRequiredInt() required int groupId,
    @Default('') String groupName,

    /// Null for 69 of the 70 groups in the live data.
    @LenientDouble() double? latitude,
    @LenientDouble() double? longitude,
  }) = _GroupModel;

  factory GroupModel.fromJson(Map<String, dynamic> json) =>
      _$GroupModelFromJson(json);
}

@freezed
abstract class ExportMemberModel with _$ExportMemberModel {
  const factory ExportMemberModel({
    required int memberId,
    required int groupId,
    @Default('') String memberCode,
    @Default('') String memberName,
    String? contactNoOwn,
    String? presentAddress,

    /// Null for all 1,543 members.
    @LenientDouble() double? latitude,
    @LenientDouble() double? longitude,
    int? showingComponentId,

    /// Null for at least one member in the live data, so this is not assumed
    /// present. The live server sends `generalSaving`; the vendor spec spells
    /// it `generalSavings` — either is read.
    @JsonKey(readValue: readGeneralSaving) GeneralSavingModel? generalSaving,
    @Default(<ExportLoanModel>[]) List<ExportLoanModel> loans,

    /// Empty for every member in every register — the DPS/FDR shape has never
    /// been observed. Kept as raw JSON so real data can be captured verbatim
    /// the first time it appears, rather than silently dropped by a model that
    /// guessed the field names wrong.
    @Default(<Map<String, dynamic>>[]) List<Map<String, dynamic>> termSavings,
    @Default(<ExportReportModel>[]) List<ExportReportModel> reports,
  }) = _ExportMemberModel;

  factory ExportMemberModel.fromJson(Map<String, dynamic> json) =>
      _$ExportMemberModelFromJson(json);
}

@freezed
abstract class GeneralSavingModel with _$GeneralSavingModel {
  const factory GeneralSavingModel({
    int? compulsorySummaryId,
    @LenientDouble() double? compulsoryAmount,
    int? voluntarySummaryId,
    @LenientDouble() double? voluntaryAmount,
  }) = _GeneralSavingModel;

  factory GeneralSavingModel.fromJson(Map<String, dynamic> json) =>
      _$GeneralSavingModelFromJson(json);
}

@freezed
abstract class ExportLoanModel with _$ExportLoanModel {
  const factory ExportLoanModel({
    required int summaryId,
    required int loanComponentId,

    /// Pre-formatted label, e.g. `G - 282.1 - Agrosor-TI46I7D`.
    @Default('') String component,

    /// Always present in the live data, and **may be negative** — a member who
    /// has overpaid carries a credit (one sits at -2000). The collection UI
    /// must not treat that as an amount to collect.
    @LenientRequiredDouble() @Default(0) double due,

    /// The instalment expected this cycle — what the collection box is
    /// pre-filled with. Null for 95% of loans in the live data. Sent as
    /// `target` by the live server, `Target` in the vendor spec; either is read.
    @JsonKey(readValue: readEitherCase) @LenientDouble() double? target,

    /// What settles the loan early — the rebate box's pre-fill. Null for 82%
    /// of loans. `realizableAmount` live, `RealizableAmount` in the spec.
    @JsonKey(readValue: readEitherCase)
    @LenientDouble()
    double? realizableAmount,
  }) = _ExportLoanModel;

  factory ExportLoanModel.fromJson(Map<String, dynamic> json) =>
      _$ExportLoanModelFromJson(json);
}

/// One historical transaction row on a member's statement.
@freezed
abstract class ExportReportModel with _$ExportReportModel {
  const factory ExportReportModel({
    String? date,
    @LenientDouble() double? receipt,
    @LenientDouble() double? payment,
    String? loanNo,
    String? disburseDate,
    @LenientDouble() double? disbursePrinciple,
    @LenientDouble() double? disburseServiceCharge,
    @LenientDouble() double? principalRepayment,
    @LenientDouble() double? serviceChargeRepayment,
    @LenientDouble() double? installment,
    @LenientDouble() double? principalAmount,
    @LenientDouble() double? serviceCharge,
  }) = _ExportReportModel;

  factory ExportReportModel.fromJson(Map<String, dynamic> json) =>
      _$ExportReportModelFromJson(json);
}
