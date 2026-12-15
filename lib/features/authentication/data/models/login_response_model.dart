import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/network/lenient_json.dart';

part 'login_response_model.freezed.dart';
part 'login_response_model.g.dart';

/// The `data` object of a successful sign-in.
///
/// Modelled from a live capture (`test/fixtures/login_response.json`).
///
/// **Every integer field here decodes through [LenientInt].** The server is
/// inconsistent about numeric types *within the same response*: `userId` and
/// `role_id` arrive quoted while `employeeId`, `office_id` and `module_id` do
/// not. Casting directly throws, and because that happens inside the login
/// parse, the failure presents as "could not read the server response" with no
/// way to sign in.
@freezed
abstract class LoginResponseModel with _$LoginResponseModel {
  const LoginResponseModel._();

  const factory LoginResponseModel({
    /// Legacy field from the old `account/login` response. Kept for backward
    /// compatibility; new sign-in returns [authToken] only.
    @Default('') String refreshToken,

    /// The JWT used as the bearer token for every authenticated request.
    @Default('') String authToken,
    @Default(<ModuleModel>[]) List<ModuleModel> modules,
    PersonalModel? personal,
    @Default(false) bool isPrivilegedUser,
  }) = _LoginResponseModel;

  /// The single session token the app uses. Prefers [authToken] (new API) and
  /// falls back to [refreshToken] for older responses.
  String get sessionToken => authToken.isNotEmpty ? authToken : refreshToken;

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseModelFromJson(json);
}

/// One menu/module the logged-in user can reach.
///
/// NOTE: this carries a `role_id` per module and nothing finer. There are no
/// Add/Edit/View/approve flags anywhere in the login response, so the
/// role-based approval screens in Milestone 3 cannot be driven from this alone
/// — an open question for the vendor.
@freezed
abstract class ModuleModel with _$ModuleModel {
  const factory ModuleModel({
    @LenientInt() @JsonKey(name: 'module_id') int? moduleId,

    /// One *or more* role ids, quoted: `"18"` for most modules, `"22,31"` for
    /// Accounts. See [RoleIds] — reading this as a single int loses the
    /// multi-role case silently.
    @RoleIds() @JsonKey(name: 'role_id') @Default(<int>[]) List<int> roleIds,

    /// Null for every module in the live response.
    @JsonKey(name: 'role_short_code') String? roleShortCode,
    @JsonKey(name: 'module_name') String? moduleName,
    String? title,
    String? url,

    /// A FontAwesome class from the web UI, e.g. `fa fa-university`. Mapped to a
    /// Material icon in [ModuleVisuals] so the mobile app shows the same symbol
    /// an officer already associates with the module on the web.
    @JsonKey(name: 'icon_class') String? iconClass,

    /// A Bootstrap contextual class, e.g. `bg-warning`. Note the server's
    /// spelling — "secend", not "second". Kept verbatim rather than corrected,
    /// since that is the key on the wire.
    @JsonKey(name: 'secend_div_class') String? colorClass,
    @LenientInt() @JsonKey(name: 'display_order') int? displayOrder,
  }) = _ModuleModel;

  factory ModuleModel.fromJson(Map<String, dynamic> json) =>
      _$ModuleModelFromJson(json);
}

/// The logged-in field officer.
@freezed
abstract class PersonalModel with _$PersonalModel {
  const factory PersonalModel({
    /// Sent as a quoted string, e.g. `"4899"` — unlike [employeeId] beside it.
    @LenientInt() int? userId,
    @LenientInt() int? employeeId,
    @JsonKey(name: 'emp_code') String? empCode,
    @JsonKey(name: 'emp_name') String? empName,

    /// Stamped onto every uploaded collection.
    @LenientInt() @JsonKey(name: 'office_id') int? officeId,
    @JsonKey(name: 'office_name') String? officeName,
    @LenientInt() @JsonKey(name: 'office_type_id') int? officeTypeId,

    /// e.g. `Branch`.
    @JsonKey(name: 'office_type') String? officeType,
    String? email,
    String? department,
    String? designation,

    /// Empty string rather than null when the officer has no photo.
    @JsonKey(name: 'image_url') String? imageUrl,
  }) = _PersonalModel;

  factory PersonalModel.fromJson(Map<String, dynamic> json) =>
      _$PersonalModelFromJson(json);
}
