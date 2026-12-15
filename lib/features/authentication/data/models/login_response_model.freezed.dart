// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'login_response_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LoginResponseModel {

/// Legacy field from the old `account/login` response. Kept for backward
/// compatibility; new sign-in returns [authToken] only.
 String get refreshToken;/// The JWT used as the bearer token for every authenticated request.
 String get authToken; List<ModuleModel> get modules; PersonalModel? get personal; bool get isPrivilegedUser;
/// Create a copy of LoginResponseModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoginResponseModelCopyWith<LoginResponseModel> get copyWith => _$LoginResponseModelCopyWithImpl<LoginResponseModel>(this as LoginResponseModel, _$identity);

  /// Serializes this LoginResponseModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoginResponseModel&&(identical(other.refreshToken, refreshToken) || other.refreshToken == refreshToken)&&(identical(other.authToken, authToken) || other.authToken == authToken)&&const DeepCollectionEquality().equals(other.modules, modules)&&(identical(other.personal, personal) || other.personal == personal)&&(identical(other.isPrivilegedUser, isPrivilegedUser) || other.isPrivilegedUser == isPrivilegedUser));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,refreshToken,authToken,const DeepCollectionEquality().hash(modules),personal,isPrivilegedUser);

@override
String toString() {
  return 'LoginResponseModel(refreshToken: $refreshToken, authToken: $authToken, modules: $modules, personal: $personal, isPrivilegedUser: $isPrivilegedUser)';
}


}

/// @nodoc
abstract mixin class $LoginResponseModelCopyWith<$Res>  {
  factory $LoginResponseModelCopyWith(LoginResponseModel value, $Res Function(LoginResponseModel) _then) = _$LoginResponseModelCopyWithImpl;
@useResult
$Res call({
 String refreshToken, String authToken, List<ModuleModel> modules, PersonalModel? personal, bool isPrivilegedUser
});


$PersonalModelCopyWith<$Res>? get personal;

}
/// @nodoc
class _$LoginResponseModelCopyWithImpl<$Res>
    implements $LoginResponseModelCopyWith<$Res> {
  _$LoginResponseModelCopyWithImpl(this._self, this._then);

  final LoginResponseModel _self;
  final $Res Function(LoginResponseModel) _then;

/// Create a copy of LoginResponseModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? refreshToken = null,Object? authToken = null,Object? modules = null,Object? personal = freezed,Object? isPrivilegedUser = null,}) {
  return _then(_self.copyWith(
refreshToken: null == refreshToken ? _self.refreshToken : refreshToken // ignore: cast_nullable_to_non_nullable
as String,authToken: null == authToken ? _self.authToken : authToken // ignore: cast_nullable_to_non_nullable
as String,modules: null == modules ? _self.modules : modules // ignore: cast_nullable_to_non_nullable
as List<ModuleModel>,personal: freezed == personal ? _self.personal : personal // ignore: cast_nullable_to_non_nullable
as PersonalModel?,isPrivilegedUser: null == isPrivilegedUser ? _self.isPrivilegedUser : isPrivilegedUser // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of LoginResponseModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PersonalModelCopyWith<$Res>? get personal {
    if (_self.personal == null) {
    return null;
  }

  return $PersonalModelCopyWith<$Res>(_self.personal!, (value) {
    return _then(_self.copyWith(personal: value));
  });
}
}


/// Adds pattern-matching-related methods to [LoginResponseModel].
extension LoginResponseModelPatterns on LoginResponseModel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LoginResponseModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LoginResponseModel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LoginResponseModel value)  $default,){
final _that = this;
switch (_that) {
case _LoginResponseModel():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LoginResponseModel value)?  $default,){
final _that = this;
switch (_that) {
case _LoginResponseModel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String refreshToken,  String authToken,  List<ModuleModel> modules,  PersonalModel? personal,  bool isPrivilegedUser)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LoginResponseModel() when $default != null:
return $default(_that.refreshToken,_that.authToken,_that.modules,_that.personal,_that.isPrivilegedUser);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String refreshToken,  String authToken,  List<ModuleModel> modules,  PersonalModel? personal,  bool isPrivilegedUser)  $default,) {final _that = this;
switch (_that) {
case _LoginResponseModel():
return $default(_that.refreshToken,_that.authToken,_that.modules,_that.personal,_that.isPrivilegedUser);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String refreshToken,  String authToken,  List<ModuleModel> modules,  PersonalModel? personal,  bool isPrivilegedUser)?  $default,) {final _that = this;
switch (_that) {
case _LoginResponseModel() when $default != null:
return $default(_that.refreshToken,_that.authToken,_that.modules,_that.personal,_that.isPrivilegedUser);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LoginResponseModel extends LoginResponseModel {
  const _LoginResponseModel({this.refreshToken = '', this.authToken = '', final  List<ModuleModel> modules = const <ModuleModel>[], this.personal, this.isPrivilegedUser = false}): _modules = modules,super._();
  factory _LoginResponseModel.fromJson(Map<String, dynamic> json) => _$LoginResponseModelFromJson(json);

/// Legacy field from the old `account/login` response. Kept for backward
/// compatibility; new sign-in returns [authToken] only.
@override@JsonKey() final  String refreshToken;
/// The JWT used as the bearer token for every authenticated request.
@override@JsonKey() final  String authToken;
 final  List<ModuleModel> _modules;
@override@JsonKey() List<ModuleModel> get modules {
  if (_modules is EqualUnmodifiableListView) return _modules;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_modules);
}

@override final  PersonalModel? personal;
@override@JsonKey() final  bool isPrivilegedUser;

/// Create a copy of LoginResponseModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoginResponseModelCopyWith<_LoginResponseModel> get copyWith => __$LoginResponseModelCopyWithImpl<_LoginResponseModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LoginResponseModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoginResponseModel&&(identical(other.refreshToken, refreshToken) || other.refreshToken == refreshToken)&&(identical(other.authToken, authToken) || other.authToken == authToken)&&const DeepCollectionEquality().equals(other._modules, _modules)&&(identical(other.personal, personal) || other.personal == personal)&&(identical(other.isPrivilegedUser, isPrivilegedUser) || other.isPrivilegedUser == isPrivilegedUser));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,refreshToken,authToken,const DeepCollectionEquality().hash(_modules),personal,isPrivilegedUser);

@override
String toString() {
  return 'LoginResponseModel(refreshToken: $refreshToken, authToken: $authToken, modules: $modules, personal: $personal, isPrivilegedUser: $isPrivilegedUser)';
}


}

/// @nodoc
abstract mixin class _$LoginResponseModelCopyWith<$Res> implements $LoginResponseModelCopyWith<$Res> {
  factory _$LoginResponseModelCopyWith(_LoginResponseModel value, $Res Function(_LoginResponseModel) _then) = __$LoginResponseModelCopyWithImpl;
@override @useResult
$Res call({
 String refreshToken, String authToken, List<ModuleModel> modules, PersonalModel? personal, bool isPrivilegedUser
});


@override $PersonalModelCopyWith<$Res>? get personal;

}
/// @nodoc
class __$LoginResponseModelCopyWithImpl<$Res>
    implements _$LoginResponseModelCopyWith<$Res> {
  __$LoginResponseModelCopyWithImpl(this._self, this._then);

  final _LoginResponseModel _self;
  final $Res Function(_LoginResponseModel) _then;

/// Create a copy of LoginResponseModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? refreshToken = null,Object? authToken = null,Object? modules = null,Object? personal = freezed,Object? isPrivilegedUser = null,}) {
  return _then(_LoginResponseModel(
refreshToken: null == refreshToken ? _self.refreshToken : refreshToken // ignore: cast_nullable_to_non_nullable
as String,authToken: null == authToken ? _self.authToken : authToken // ignore: cast_nullable_to_non_nullable
as String,modules: null == modules ? _self._modules : modules // ignore: cast_nullable_to_non_nullable
as List<ModuleModel>,personal: freezed == personal ? _self.personal : personal // ignore: cast_nullable_to_non_nullable
as PersonalModel?,isPrivilegedUser: null == isPrivilegedUser ? _self.isPrivilegedUser : isPrivilegedUser // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of LoginResponseModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PersonalModelCopyWith<$Res>? get personal {
    if (_self.personal == null) {
    return null;
  }

  return $PersonalModelCopyWith<$Res>(_self.personal!, (value) {
    return _then(_self.copyWith(personal: value));
  });
}
}


/// @nodoc
mixin _$ModuleModel {

@LenientInt()@JsonKey(name: 'module_id') int? get moduleId;/// One *or more* role ids, quoted: `"18"` for most modules, `"22,31"` for
/// Accounts. See [RoleIds] — reading this as a single int loses the
/// multi-role case silently.
@RoleIds()@JsonKey(name: 'role_id') List<int> get roleIds;/// Null for every module in the live response.
@JsonKey(name: 'role_short_code') String? get roleShortCode;@JsonKey(name: 'module_name') String? get moduleName; String? get title; String? get url;/// A FontAwesome class from the web UI, e.g. `fa fa-university`. Mapped to a
/// Material icon in [ModuleVisuals] so the mobile app shows the same symbol
/// an officer already associates with the module on the web.
@JsonKey(name: 'icon_class') String? get iconClass;/// A Bootstrap contextual class, e.g. `bg-warning`. Note the server's
/// spelling — "secend", not "second". Kept verbatim rather than corrected,
/// since that is the key on the wire.
@JsonKey(name: 'secend_div_class') String? get colorClass;@LenientInt()@JsonKey(name: 'display_order') int? get displayOrder;
/// Create a copy of ModuleModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ModuleModelCopyWith<ModuleModel> get copyWith => _$ModuleModelCopyWithImpl<ModuleModel>(this as ModuleModel, _$identity);

  /// Serializes this ModuleModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ModuleModel&&(identical(other.moduleId, moduleId) || other.moduleId == moduleId)&&const DeepCollectionEquality().equals(other.roleIds, roleIds)&&(identical(other.roleShortCode, roleShortCode) || other.roleShortCode == roleShortCode)&&(identical(other.moduleName, moduleName) || other.moduleName == moduleName)&&(identical(other.title, title) || other.title == title)&&(identical(other.url, url) || other.url == url)&&(identical(other.iconClass, iconClass) || other.iconClass == iconClass)&&(identical(other.colorClass, colorClass) || other.colorClass == colorClass)&&(identical(other.displayOrder, displayOrder) || other.displayOrder == displayOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,moduleId,const DeepCollectionEquality().hash(roleIds),roleShortCode,moduleName,title,url,iconClass,colorClass,displayOrder);

@override
String toString() {
  return 'ModuleModel(moduleId: $moduleId, roleIds: $roleIds, roleShortCode: $roleShortCode, moduleName: $moduleName, title: $title, url: $url, iconClass: $iconClass, colorClass: $colorClass, displayOrder: $displayOrder)';
}


}

/// @nodoc
abstract mixin class $ModuleModelCopyWith<$Res>  {
  factory $ModuleModelCopyWith(ModuleModel value, $Res Function(ModuleModel) _then) = _$ModuleModelCopyWithImpl;
@useResult
$Res call({
@LenientInt()@JsonKey(name: 'module_id') int? moduleId,@RoleIds()@JsonKey(name: 'role_id') List<int> roleIds,@JsonKey(name: 'role_short_code') String? roleShortCode,@JsonKey(name: 'module_name') String? moduleName, String? title, String? url,@JsonKey(name: 'icon_class') String? iconClass,@JsonKey(name: 'secend_div_class') String? colorClass,@LenientInt()@JsonKey(name: 'display_order') int? displayOrder
});




}
/// @nodoc
class _$ModuleModelCopyWithImpl<$Res>
    implements $ModuleModelCopyWith<$Res> {
  _$ModuleModelCopyWithImpl(this._self, this._then);

  final ModuleModel _self;
  final $Res Function(ModuleModel) _then;

/// Create a copy of ModuleModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? moduleId = freezed,Object? roleIds = null,Object? roleShortCode = freezed,Object? moduleName = freezed,Object? title = freezed,Object? url = freezed,Object? iconClass = freezed,Object? colorClass = freezed,Object? displayOrder = freezed,}) {
  return _then(_self.copyWith(
moduleId: freezed == moduleId ? _self.moduleId : moduleId // ignore: cast_nullable_to_non_nullable
as int?,roleIds: null == roleIds ? _self.roleIds : roleIds // ignore: cast_nullable_to_non_nullable
as List<int>,roleShortCode: freezed == roleShortCode ? _self.roleShortCode : roleShortCode // ignore: cast_nullable_to_non_nullable
as String?,moduleName: freezed == moduleName ? _self.moduleName : moduleName // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,iconClass: freezed == iconClass ? _self.iconClass : iconClass // ignore: cast_nullable_to_non_nullable
as String?,colorClass: freezed == colorClass ? _self.colorClass : colorClass // ignore: cast_nullable_to_non_nullable
as String?,displayOrder: freezed == displayOrder ? _self.displayOrder : displayOrder // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ModuleModel].
extension ModuleModelPatterns on ModuleModel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ModuleModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ModuleModel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ModuleModel value)  $default,){
final _that = this;
switch (_that) {
case _ModuleModel():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ModuleModel value)?  $default,){
final _that = this;
switch (_that) {
case _ModuleModel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@LenientInt()@JsonKey(name: 'module_id')  int? moduleId, @RoleIds()@JsonKey(name: 'role_id')  List<int> roleIds, @JsonKey(name: 'role_short_code')  String? roleShortCode, @JsonKey(name: 'module_name')  String? moduleName,  String? title,  String? url, @JsonKey(name: 'icon_class')  String? iconClass, @JsonKey(name: 'secend_div_class')  String? colorClass, @LenientInt()@JsonKey(name: 'display_order')  int? displayOrder)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ModuleModel() when $default != null:
return $default(_that.moduleId,_that.roleIds,_that.roleShortCode,_that.moduleName,_that.title,_that.url,_that.iconClass,_that.colorClass,_that.displayOrder);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@LenientInt()@JsonKey(name: 'module_id')  int? moduleId, @RoleIds()@JsonKey(name: 'role_id')  List<int> roleIds, @JsonKey(name: 'role_short_code')  String? roleShortCode, @JsonKey(name: 'module_name')  String? moduleName,  String? title,  String? url, @JsonKey(name: 'icon_class')  String? iconClass, @JsonKey(name: 'secend_div_class')  String? colorClass, @LenientInt()@JsonKey(name: 'display_order')  int? displayOrder)  $default,) {final _that = this;
switch (_that) {
case _ModuleModel():
return $default(_that.moduleId,_that.roleIds,_that.roleShortCode,_that.moduleName,_that.title,_that.url,_that.iconClass,_that.colorClass,_that.displayOrder);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@LenientInt()@JsonKey(name: 'module_id')  int? moduleId, @RoleIds()@JsonKey(name: 'role_id')  List<int> roleIds, @JsonKey(name: 'role_short_code')  String? roleShortCode, @JsonKey(name: 'module_name')  String? moduleName,  String? title,  String? url, @JsonKey(name: 'icon_class')  String? iconClass, @JsonKey(name: 'secend_div_class')  String? colorClass, @LenientInt()@JsonKey(name: 'display_order')  int? displayOrder)?  $default,) {final _that = this;
switch (_that) {
case _ModuleModel() when $default != null:
return $default(_that.moduleId,_that.roleIds,_that.roleShortCode,_that.moduleName,_that.title,_that.url,_that.iconClass,_that.colorClass,_that.displayOrder);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ModuleModel implements ModuleModel {
  const _ModuleModel({@LenientInt()@JsonKey(name: 'module_id') this.moduleId, @RoleIds()@JsonKey(name: 'role_id') final  List<int> roleIds = const <int>[], @JsonKey(name: 'role_short_code') this.roleShortCode, @JsonKey(name: 'module_name') this.moduleName, this.title, this.url, @JsonKey(name: 'icon_class') this.iconClass, @JsonKey(name: 'secend_div_class') this.colorClass, @LenientInt()@JsonKey(name: 'display_order') this.displayOrder}): _roleIds = roleIds;
  factory _ModuleModel.fromJson(Map<String, dynamic> json) => _$ModuleModelFromJson(json);

@override@LenientInt()@JsonKey(name: 'module_id') final  int? moduleId;
/// One *or more* role ids, quoted: `"18"` for most modules, `"22,31"` for
/// Accounts. See [RoleIds] — reading this as a single int loses the
/// multi-role case silently.
 final  List<int> _roleIds;
/// One *or more* role ids, quoted: `"18"` for most modules, `"22,31"` for
/// Accounts. See [RoleIds] — reading this as a single int loses the
/// multi-role case silently.
@override@RoleIds()@JsonKey(name: 'role_id') List<int> get roleIds {
  if (_roleIds is EqualUnmodifiableListView) return _roleIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_roleIds);
}

/// Null for every module in the live response.
@override@JsonKey(name: 'role_short_code') final  String? roleShortCode;
@override@JsonKey(name: 'module_name') final  String? moduleName;
@override final  String? title;
@override final  String? url;
/// A FontAwesome class from the web UI, e.g. `fa fa-university`. Mapped to a
/// Material icon in [ModuleVisuals] so the mobile app shows the same symbol
/// an officer already associates with the module on the web.
@override@JsonKey(name: 'icon_class') final  String? iconClass;
/// A Bootstrap contextual class, e.g. `bg-warning`. Note the server's
/// spelling — "secend", not "second". Kept verbatim rather than corrected,
/// since that is the key on the wire.
@override@JsonKey(name: 'secend_div_class') final  String? colorClass;
@override@LenientInt()@JsonKey(name: 'display_order') final  int? displayOrder;

/// Create a copy of ModuleModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ModuleModelCopyWith<_ModuleModel> get copyWith => __$ModuleModelCopyWithImpl<_ModuleModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ModuleModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ModuleModel&&(identical(other.moduleId, moduleId) || other.moduleId == moduleId)&&const DeepCollectionEquality().equals(other._roleIds, _roleIds)&&(identical(other.roleShortCode, roleShortCode) || other.roleShortCode == roleShortCode)&&(identical(other.moduleName, moduleName) || other.moduleName == moduleName)&&(identical(other.title, title) || other.title == title)&&(identical(other.url, url) || other.url == url)&&(identical(other.iconClass, iconClass) || other.iconClass == iconClass)&&(identical(other.colorClass, colorClass) || other.colorClass == colorClass)&&(identical(other.displayOrder, displayOrder) || other.displayOrder == displayOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,moduleId,const DeepCollectionEquality().hash(_roleIds),roleShortCode,moduleName,title,url,iconClass,colorClass,displayOrder);

@override
String toString() {
  return 'ModuleModel(moduleId: $moduleId, roleIds: $roleIds, roleShortCode: $roleShortCode, moduleName: $moduleName, title: $title, url: $url, iconClass: $iconClass, colorClass: $colorClass, displayOrder: $displayOrder)';
}


}

/// @nodoc
abstract mixin class _$ModuleModelCopyWith<$Res> implements $ModuleModelCopyWith<$Res> {
  factory _$ModuleModelCopyWith(_ModuleModel value, $Res Function(_ModuleModel) _then) = __$ModuleModelCopyWithImpl;
@override @useResult
$Res call({
@LenientInt()@JsonKey(name: 'module_id') int? moduleId,@RoleIds()@JsonKey(name: 'role_id') List<int> roleIds,@JsonKey(name: 'role_short_code') String? roleShortCode,@JsonKey(name: 'module_name') String? moduleName, String? title, String? url,@JsonKey(name: 'icon_class') String? iconClass,@JsonKey(name: 'secend_div_class') String? colorClass,@LenientInt()@JsonKey(name: 'display_order') int? displayOrder
});




}
/// @nodoc
class __$ModuleModelCopyWithImpl<$Res>
    implements _$ModuleModelCopyWith<$Res> {
  __$ModuleModelCopyWithImpl(this._self, this._then);

  final _ModuleModel _self;
  final $Res Function(_ModuleModel) _then;

/// Create a copy of ModuleModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? moduleId = freezed,Object? roleIds = null,Object? roleShortCode = freezed,Object? moduleName = freezed,Object? title = freezed,Object? url = freezed,Object? iconClass = freezed,Object? colorClass = freezed,Object? displayOrder = freezed,}) {
  return _then(_ModuleModel(
moduleId: freezed == moduleId ? _self.moduleId : moduleId // ignore: cast_nullable_to_non_nullable
as int?,roleIds: null == roleIds ? _self._roleIds : roleIds // ignore: cast_nullable_to_non_nullable
as List<int>,roleShortCode: freezed == roleShortCode ? _self.roleShortCode : roleShortCode // ignore: cast_nullable_to_non_nullable
as String?,moduleName: freezed == moduleName ? _self.moduleName : moduleName // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,iconClass: freezed == iconClass ? _self.iconClass : iconClass // ignore: cast_nullable_to_non_nullable
as String?,colorClass: freezed == colorClass ? _self.colorClass : colorClass // ignore: cast_nullable_to_non_nullable
as String?,displayOrder: freezed == displayOrder ? _self.displayOrder : displayOrder // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$PersonalModel {

/// Sent as a quoted string, e.g. `"4899"` — unlike [employeeId] beside it.
@LenientInt() int? get userId;@LenientInt() int? get employeeId;@JsonKey(name: 'emp_code') String? get empCode;@JsonKey(name: 'emp_name') String? get empName;/// Stamped onto every uploaded collection.
@LenientInt()@JsonKey(name: 'office_id') int? get officeId;@JsonKey(name: 'office_name') String? get officeName;@LenientInt()@JsonKey(name: 'office_type_id') int? get officeTypeId;/// e.g. `Branch`.
@JsonKey(name: 'office_type') String? get officeType; String? get email; String? get department; String? get designation;/// Empty string rather than null when the officer has no photo.
@JsonKey(name: 'image_url') String? get imageUrl;
/// Create a copy of PersonalModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PersonalModelCopyWith<PersonalModel> get copyWith => _$PersonalModelCopyWithImpl<PersonalModel>(this as PersonalModel, _$identity);

  /// Serializes this PersonalModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonalModel&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.employeeId, employeeId) || other.employeeId == employeeId)&&(identical(other.empCode, empCode) || other.empCode == empCode)&&(identical(other.empName, empName) || other.empName == empName)&&(identical(other.officeId, officeId) || other.officeId == officeId)&&(identical(other.officeName, officeName) || other.officeName == officeName)&&(identical(other.officeTypeId, officeTypeId) || other.officeTypeId == officeTypeId)&&(identical(other.officeType, officeType) || other.officeType == officeType)&&(identical(other.email, email) || other.email == email)&&(identical(other.department, department) || other.department == department)&&(identical(other.designation, designation) || other.designation == designation)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,userId,employeeId,empCode,empName,officeId,officeName,officeTypeId,officeType,email,department,designation,imageUrl);

@override
String toString() {
  return 'PersonalModel(userId: $userId, employeeId: $employeeId, empCode: $empCode, empName: $empName, officeId: $officeId, officeName: $officeName, officeTypeId: $officeTypeId, officeType: $officeType, email: $email, department: $department, designation: $designation, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class $PersonalModelCopyWith<$Res>  {
  factory $PersonalModelCopyWith(PersonalModel value, $Res Function(PersonalModel) _then) = _$PersonalModelCopyWithImpl;
@useResult
$Res call({
@LenientInt() int? userId,@LenientInt() int? employeeId,@JsonKey(name: 'emp_code') String? empCode,@JsonKey(name: 'emp_name') String? empName,@LenientInt()@JsonKey(name: 'office_id') int? officeId,@JsonKey(name: 'office_name') String? officeName,@LenientInt()@JsonKey(name: 'office_type_id') int? officeTypeId,@JsonKey(name: 'office_type') String? officeType, String? email, String? department, String? designation,@JsonKey(name: 'image_url') String? imageUrl
});




}
/// @nodoc
class _$PersonalModelCopyWithImpl<$Res>
    implements $PersonalModelCopyWith<$Res> {
  _$PersonalModelCopyWithImpl(this._self, this._then);

  final PersonalModel _self;
  final $Res Function(PersonalModel) _then;

/// Create a copy of PersonalModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = freezed,Object? employeeId = freezed,Object? empCode = freezed,Object? empName = freezed,Object? officeId = freezed,Object? officeName = freezed,Object? officeTypeId = freezed,Object? officeType = freezed,Object? email = freezed,Object? department = freezed,Object? designation = freezed,Object? imageUrl = freezed,}) {
  return _then(_self.copyWith(
userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as int?,employeeId: freezed == employeeId ? _self.employeeId : employeeId // ignore: cast_nullable_to_non_nullable
as int?,empCode: freezed == empCode ? _self.empCode : empCode // ignore: cast_nullable_to_non_nullable
as String?,empName: freezed == empName ? _self.empName : empName // ignore: cast_nullable_to_non_nullable
as String?,officeId: freezed == officeId ? _self.officeId : officeId // ignore: cast_nullable_to_non_nullable
as int?,officeName: freezed == officeName ? _self.officeName : officeName // ignore: cast_nullable_to_non_nullable
as String?,officeTypeId: freezed == officeTypeId ? _self.officeTypeId : officeTypeId // ignore: cast_nullable_to_non_nullable
as int?,officeType: freezed == officeType ? _self.officeType : officeType // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,department: freezed == department ? _self.department : department // ignore: cast_nullable_to_non_nullable
as String?,designation: freezed == designation ? _self.designation : designation // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PersonalModel].
extension PersonalModelPatterns on PersonalModel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PersonalModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PersonalModel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PersonalModel value)  $default,){
final _that = this;
switch (_that) {
case _PersonalModel():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PersonalModel value)?  $default,){
final _that = this;
switch (_that) {
case _PersonalModel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@LenientInt()  int? userId, @LenientInt()  int? employeeId, @JsonKey(name: 'emp_code')  String? empCode, @JsonKey(name: 'emp_name')  String? empName, @LenientInt()@JsonKey(name: 'office_id')  int? officeId, @JsonKey(name: 'office_name')  String? officeName, @LenientInt()@JsonKey(name: 'office_type_id')  int? officeTypeId, @JsonKey(name: 'office_type')  String? officeType,  String? email,  String? department,  String? designation, @JsonKey(name: 'image_url')  String? imageUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PersonalModel() when $default != null:
return $default(_that.userId,_that.employeeId,_that.empCode,_that.empName,_that.officeId,_that.officeName,_that.officeTypeId,_that.officeType,_that.email,_that.department,_that.designation,_that.imageUrl);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@LenientInt()  int? userId, @LenientInt()  int? employeeId, @JsonKey(name: 'emp_code')  String? empCode, @JsonKey(name: 'emp_name')  String? empName, @LenientInt()@JsonKey(name: 'office_id')  int? officeId, @JsonKey(name: 'office_name')  String? officeName, @LenientInt()@JsonKey(name: 'office_type_id')  int? officeTypeId, @JsonKey(name: 'office_type')  String? officeType,  String? email,  String? department,  String? designation, @JsonKey(name: 'image_url')  String? imageUrl)  $default,) {final _that = this;
switch (_that) {
case _PersonalModel():
return $default(_that.userId,_that.employeeId,_that.empCode,_that.empName,_that.officeId,_that.officeName,_that.officeTypeId,_that.officeType,_that.email,_that.department,_that.designation,_that.imageUrl);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@LenientInt()  int? userId, @LenientInt()  int? employeeId, @JsonKey(name: 'emp_code')  String? empCode, @JsonKey(name: 'emp_name')  String? empName, @LenientInt()@JsonKey(name: 'office_id')  int? officeId, @JsonKey(name: 'office_name')  String? officeName, @LenientInt()@JsonKey(name: 'office_type_id')  int? officeTypeId, @JsonKey(name: 'office_type')  String? officeType,  String? email,  String? department,  String? designation, @JsonKey(name: 'image_url')  String? imageUrl)?  $default,) {final _that = this;
switch (_that) {
case _PersonalModel() when $default != null:
return $default(_that.userId,_that.employeeId,_that.empCode,_that.empName,_that.officeId,_that.officeName,_that.officeTypeId,_that.officeType,_that.email,_that.department,_that.designation,_that.imageUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PersonalModel implements PersonalModel {
  const _PersonalModel({@LenientInt() this.userId, @LenientInt() this.employeeId, @JsonKey(name: 'emp_code') this.empCode, @JsonKey(name: 'emp_name') this.empName, @LenientInt()@JsonKey(name: 'office_id') this.officeId, @JsonKey(name: 'office_name') this.officeName, @LenientInt()@JsonKey(name: 'office_type_id') this.officeTypeId, @JsonKey(name: 'office_type') this.officeType, this.email, this.department, this.designation, @JsonKey(name: 'image_url') this.imageUrl});
  factory _PersonalModel.fromJson(Map<String, dynamic> json) => _$PersonalModelFromJson(json);

/// Sent as a quoted string, e.g. `"4899"` — unlike [employeeId] beside it.
@override@LenientInt() final  int? userId;
@override@LenientInt() final  int? employeeId;
@override@JsonKey(name: 'emp_code') final  String? empCode;
@override@JsonKey(name: 'emp_name') final  String? empName;
/// Stamped onto every uploaded collection.
@override@LenientInt()@JsonKey(name: 'office_id') final  int? officeId;
@override@JsonKey(name: 'office_name') final  String? officeName;
@override@LenientInt()@JsonKey(name: 'office_type_id') final  int? officeTypeId;
/// e.g. `Branch`.
@override@JsonKey(name: 'office_type') final  String? officeType;
@override final  String? email;
@override final  String? department;
@override final  String? designation;
/// Empty string rather than null when the officer has no photo.
@override@JsonKey(name: 'image_url') final  String? imageUrl;

/// Create a copy of PersonalModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PersonalModelCopyWith<_PersonalModel> get copyWith => __$PersonalModelCopyWithImpl<_PersonalModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PersonalModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PersonalModel&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.employeeId, employeeId) || other.employeeId == employeeId)&&(identical(other.empCode, empCode) || other.empCode == empCode)&&(identical(other.empName, empName) || other.empName == empName)&&(identical(other.officeId, officeId) || other.officeId == officeId)&&(identical(other.officeName, officeName) || other.officeName == officeName)&&(identical(other.officeTypeId, officeTypeId) || other.officeTypeId == officeTypeId)&&(identical(other.officeType, officeType) || other.officeType == officeType)&&(identical(other.email, email) || other.email == email)&&(identical(other.department, department) || other.department == department)&&(identical(other.designation, designation) || other.designation == designation)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,userId,employeeId,empCode,empName,officeId,officeName,officeTypeId,officeType,email,department,designation,imageUrl);

@override
String toString() {
  return 'PersonalModel(userId: $userId, employeeId: $employeeId, empCode: $empCode, empName: $empName, officeId: $officeId, officeName: $officeName, officeTypeId: $officeTypeId, officeType: $officeType, email: $email, department: $department, designation: $designation, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class _$PersonalModelCopyWith<$Res> implements $PersonalModelCopyWith<$Res> {
  factory _$PersonalModelCopyWith(_PersonalModel value, $Res Function(_PersonalModel) _then) = __$PersonalModelCopyWithImpl;
@override @useResult
$Res call({
@LenientInt() int? userId,@LenientInt() int? employeeId,@JsonKey(name: 'emp_code') String? empCode,@JsonKey(name: 'emp_name') String? empName,@LenientInt()@JsonKey(name: 'office_id') int? officeId,@JsonKey(name: 'office_name') String? officeName,@LenientInt()@JsonKey(name: 'office_type_id') int? officeTypeId,@JsonKey(name: 'office_type') String? officeType, String? email, String? department, String? designation,@JsonKey(name: 'image_url') String? imageUrl
});




}
/// @nodoc
class __$PersonalModelCopyWithImpl<$Res>
    implements _$PersonalModelCopyWith<$Res> {
  __$PersonalModelCopyWithImpl(this._self, this._then);

  final _PersonalModel _self;
  final $Res Function(_PersonalModel) _then;

/// Create a copy of PersonalModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = freezed,Object? employeeId = freezed,Object? empCode = freezed,Object? empName = freezed,Object? officeId = freezed,Object? officeName = freezed,Object? officeTypeId = freezed,Object? officeType = freezed,Object? email = freezed,Object? department = freezed,Object? designation = freezed,Object? imageUrl = freezed,}) {
  return _then(_PersonalModel(
userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as int?,employeeId: freezed == employeeId ? _self.employeeId : employeeId // ignore: cast_nullable_to_non_nullable
as int?,empCode: freezed == empCode ? _self.empCode : empCode // ignore: cast_nullable_to_non_nullable
as String?,empName: freezed == empName ? _self.empName : empName // ignore: cast_nullable_to_non_nullable
as String?,officeId: freezed == officeId ? _self.officeId : officeId // ignore: cast_nullable_to_non_nullable
as int?,officeName: freezed == officeName ? _self.officeName : officeName // ignore: cast_nullable_to_non_nullable
as String?,officeTypeId: freezed == officeTypeId ? _self.officeTypeId : officeTypeId // ignore: cast_nullable_to_non_nullable
as int?,officeType: freezed == officeType ? _self.officeType : officeType // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,department: freezed == department ? _self.department : department // ignore: cast_nullable_to_non_nullable
as String?,designation: freezed == designation ? _self.designation : designation // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
