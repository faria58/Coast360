// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'export_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ExportModel {

 String? get transactionDate; List<RegisterModel>? get registers; List<ComponentModel>? get components; List<PurposeModel>? get purposes; List<GroupModel>? get groups; List<ExportMemberModel>? get members; List<GeoLocationModel>? get geolocations; List<Map<String, dynamic>>? get occupation; List<Map<String, dynamic>>? get maritalStatus; List<Map<String, dynamic>>? get gender; List<Map<String, dynamic>>? get academicQualification; List<Map<String, dynamic>>? get remarks;
/// Create a copy of ExportModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportModelCopyWith<ExportModel> get copyWith => _$ExportModelCopyWithImpl<ExportModel>(this as ExportModel, _$identity);

  /// Serializes this ExportModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportModel&&(identical(other.transactionDate, transactionDate) || other.transactionDate == transactionDate)&&const DeepCollectionEquality().equals(other.registers, registers)&&const DeepCollectionEquality().equals(other.components, components)&&const DeepCollectionEquality().equals(other.purposes, purposes)&&const DeepCollectionEquality().equals(other.groups, groups)&&const DeepCollectionEquality().equals(other.members, members)&&const DeepCollectionEquality().equals(other.geolocations, geolocations)&&const DeepCollectionEquality().equals(other.occupation, occupation)&&const DeepCollectionEquality().equals(other.maritalStatus, maritalStatus)&&const DeepCollectionEquality().equals(other.gender, gender)&&const DeepCollectionEquality().equals(other.academicQualification, academicQualification)&&const DeepCollectionEquality().equals(other.remarks, remarks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,transactionDate,const DeepCollectionEquality().hash(registers),const DeepCollectionEquality().hash(components),const DeepCollectionEquality().hash(purposes),const DeepCollectionEquality().hash(groups),const DeepCollectionEquality().hash(members),const DeepCollectionEquality().hash(geolocations),const DeepCollectionEquality().hash(occupation),const DeepCollectionEquality().hash(maritalStatus),const DeepCollectionEquality().hash(gender),const DeepCollectionEquality().hash(academicQualification),const DeepCollectionEquality().hash(remarks));

@override
String toString() {
  return 'ExportModel(transactionDate: $transactionDate, registers: $registers, components: $components, purposes: $purposes, groups: $groups, members: $members, geolocations: $geolocations, occupation: $occupation, maritalStatus: $maritalStatus, gender: $gender, academicQualification: $academicQualification, remarks: $remarks)';
}


}

/// @nodoc
abstract mixin class $ExportModelCopyWith<$Res>  {
  factory $ExportModelCopyWith(ExportModel value, $Res Function(ExportModel) _then) = _$ExportModelCopyWithImpl;
@useResult
$Res call({
 String? transactionDate, List<RegisterModel>? registers, List<ComponentModel>? components, List<PurposeModel>? purposes, List<GroupModel>? groups, List<ExportMemberModel>? members, List<GeoLocationModel>? geolocations, List<Map<String, dynamic>>? occupation, List<Map<String, dynamic>>? maritalStatus, List<Map<String, dynamic>>? gender, List<Map<String, dynamic>>? academicQualification, List<Map<String, dynamic>>? remarks
});




}
/// @nodoc
class _$ExportModelCopyWithImpl<$Res>
    implements $ExportModelCopyWith<$Res> {
  _$ExportModelCopyWithImpl(this._self, this._then);

  final ExportModel _self;
  final $Res Function(ExportModel) _then;

/// Create a copy of ExportModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? transactionDate = freezed,Object? registers = freezed,Object? components = freezed,Object? purposes = freezed,Object? groups = freezed,Object? members = freezed,Object? geolocations = freezed,Object? occupation = freezed,Object? maritalStatus = freezed,Object? gender = freezed,Object? academicQualification = freezed,Object? remarks = freezed,}) {
  return _then(_self.copyWith(
transactionDate: freezed == transactionDate ? _self.transactionDate : transactionDate // ignore: cast_nullable_to_non_nullable
as String?,registers: freezed == registers ? _self.registers : registers // ignore: cast_nullable_to_non_nullable
as List<RegisterModel>?,components: freezed == components ? _self.components : components // ignore: cast_nullable_to_non_nullable
as List<ComponentModel>?,purposes: freezed == purposes ? _self.purposes : purposes // ignore: cast_nullable_to_non_nullable
as List<PurposeModel>?,groups: freezed == groups ? _self.groups : groups // ignore: cast_nullable_to_non_nullable
as List<GroupModel>?,members: freezed == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as List<ExportMemberModel>?,geolocations: freezed == geolocations ? _self.geolocations : geolocations // ignore: cast_nullable_to_non_nullable
as List<GeoLocationModel>?,occupation: freezed == occupation ? _self.occupation : occupation // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>?,maritalStatus: freezed == maritalStatus ? _self.maritalStatus : maritalStatus // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>?,academicQualification: freezed == academicQualification ? _self.academicQualification : academicQualification // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>?,remarks: freezed == remarks ? _self.remarks : remarks // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>?,
  ));
}

}


/// Adds pattern-matching-related methods to [ExportModel].
extension ExportModelPatterns on ExportModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExportModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExportModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExportModel value)  $default,){
final _that = this;
switch (_that) {
case _ExportModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExportModel value)?  $default,){
final _that = this;
switch (_that) {
case _ExportModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? transactionDate,  List<RegisterModel>? registers,  List<ComponentModel>? components,  List<PurposeModel>? purposes,  List<GroupModel>? groups,  List<ExportMemberModel>? members,  List<GeoLocationModel>? geolocations,  List<Map<String, dynamic>>? occupation,  List<Map<String, dynamic>>? maritalStatus,  List<Map<String, dynamic>>? gender,  List<Map<String, dynamic>>? academicQualification,  List<Map<String, dynamic>>? remarks)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExportModel() when $default != null:
return $default(_that.transactionDate,_that.registers,_that.components,_that.purposes,_that.groups,_that.members,_that.geolocations,_that.occupation,_that.maritalStatus,_that.gender,_that.academicQualification,_that.remarks);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? transactionDate,  List<RegisterModel>? registers,  List<ComponentModel>? components,  List<PurposeModel>? purposes,  List<GroupModel>? groups,  List<ExportMemberModel>? members,  List<GeoLocationModel>? geolocations,  List<Map<String, dynamic>>? occupation,  List<Map<String, dynamic>>? maritalStatus,  List<Map<String, dynamic>>? gender,  List<Map<String, dynamic>>? academicQualification,  List<Map<String, dynamic>>? remarks)  $default,) {final _that = this;
switch (_that) {
case _ExportModel():
return $default(_that.transactionDate,_that.registers,_that.components,_that.purposes,_that.groups,_that.members,_that.geolocations,_that.occupation,_that.maritalStatus,_that.gender,_that.academicQualification,_that.remarks);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? transactionDate,  List<RegisterModel>? registers,  List<ComponentModel>? components,  List<PurposeModel>? purposes,  List<GroupModel>? groups,  List<ExportMemberModel>? members,  List<GeoLocationModel>? geolocations,  List<Map<String, dynamic>>? occupation,  List<Map<String, dynamic>>? maritalStatus,  List<Map<String, dynamic>>? gender,  List<Map<String, dynamic>>? academicQualification,  List<Map<String, dynamic>>? remarks)?  $default,) {final _that = this;
switch (_that) {
case _ExportModel() when $default != null:
return $default(_that.transactionDate,_that.registers,_that.components,_that.purposes,_that.groups,_that.members,_that.geolocations,_that.occupation,_that.maritalStatus,_that.gender,_that.academicQualification,_that.remarks);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExportModel implements ExportModel {
  const _ExportModel({this.transactionDate, final  List<RegisterModel>? registers, final  List<ComponentModel>? components, final  List<PurposeModel>? purposes, final  List<GroupModel>? groups, final  List<ExportMemberModel>? members, final  List<GeoLocationModel>? geolocations, final  List<Map<String, dynamic>>? occupation, final  List<Map<String, dynamic>>? maritalStatus, final  List<Map<String, dynamic>>? gender, final  List<Map<String, dynamic>>? academicQualification, final  List<Map<String, dynamic>>? remarks}): _registers = registers,_components = components,_purposes = purposes,_groups = groups,_members = members,_geolocations = geolocations,_occupation = occupation,_maritalStatus = maritalStatus,_gender = gender,_academicQualification = academicQualification,_remarks = remarks;
  factory _ExportModel.fromJson(Map<String, dynamic> json) => _$ExportModelFromJson(json);

@override final  String? transactionDate;
 final  List<RegisterModel>? _registers;
@override List<RegisterModel>? get registers {
  final value = _registers;
  if (value == null) return null;
  if (_registers is EqualUnmodifiableListView) return _registers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<ComponentModel>? _components;
@override List<ComponentModel>? get components {
  final value = _components;
  if (value == null) return null;
  if (_components is EqualUnmodifiableListView) return _components;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<PurposeModel>? _purposes;
@override List<PurposeModel>? get purposes {
  final value = _purposes;
  if (value == null) return null;
  if (_purposes is EqualUnmodifiableListView) return _purposes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<GroupModel>? _groups;
@override List<GroupModel>? get groups {
  final value = _groups;
  if (value == null) return null;
  if (_groups is EqualUnmodifiableListView) return _groups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<ExportMemberModel>? _members;
@override List<ExportMemberModel>? get members {
  final value = _members;
  if (value == null) return null;
  if (_members is EqualUnmodifiableListView) return _members;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<GeoLocationModel>? _geolocations;
@override List<GeoLocationModel>? get geolocations {
  final value = _geolocations;
  if (value == null) return null;
  if (_geolocations is EqualUnmodifiableListView) return _geolocations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<Map<String, dynamic>>? _occupation;
@override List<Map<String, dynamic>>? get occupation {
  final value = _occupation;
  if (value == null) return null;
  if (_occupation is EqualUnmodifiableListView) return _occupation;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<Map<String, dynamic>>? _maritalStatus;
@override List<Map<String, dynamic>>? get maritalStatus {
  final value = _maritalStatus;
  if (value == null) return null;
  if (_maritalStatus is EqualUnmodifiableListView) return _maritalStatus;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<Map<String, dynamic>>? _gender;
@override List<Map<String, dynamic>>? get gender {
  final value = _gender;
  if (value == null) return null;
  if (_gender is EqualUnmodifiableListView) return _gender;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<Map<String, dynamic>>? _academicQualification;
@override List<Map<String, dynamic>>? get academicQualification {
  final value = _academicQualification;
  if (value == null) return null;
  if (_academicQualification is EqualUnmodifiableListView) return _academicQualification;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<Map<String, dynamic>>? _remarks;
@override List<Map<String, dynamic>>? get remarks {
  final value = _remarks;
  if (value == null) return null;
  if (_remarks is EqualUnmodifiableListView) return _remarks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of ExportModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExportModelCopyWith<_ExportModel> get copyWith => __$ExportModelCopyWithImpl<_ExportModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExportModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExportModel&&(identical(other.transactionDate, transactionDate) || other.transactionDate == transactionDate)&&const DeepCollectionEquality().equals(other._registers, _registers)&&const DeepCollectionEquality().equals(other._components, _components)&&const DeepCollectionEquality().equals(other._purposes, _purposes)&&const DeepCollectionEquality().equals(other._groups, _groups)&&const DeepCollectionEquality().equals(other._members, _members)&&const DeepCollectionEquality().equals(other._geolocations, _geolocations)&&const DeepCollectionEquality().equals(other._occupation, _occupation)&&const DeepCollectionEquality().equals(other._maritalStatus, _maritalStatus)&&const DeepCollectionEquality().equals(other._gender, _gender)&&const DeepCollectionEquality().equals(other._academicQualification, _academicQualification)&&const DeepCollectionEquality().equals(other._remarks, _remarks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,transactionDate,const DeepCollectionEquality().hash(_registers),const DeepCollectionEquality().hash(_components),const DeepCollectionEquality().hash(_purposes),const DeepCollectionEquality().hash(_groups),const DeepCollectionEquality().hash(_members),const DeepCollectionEquality().hash(_geolocations),const DeepCollectionEquality().hash(_occupation),const DeepCollectionEquality().hash(_maritalStatus),const DeepCollectionEquality().hash(_gender),const DeepCollectionEquality().hash(_academicQualification),const DeepCollectionEquality().hash(_remarks));

@override
String toString() {
  return 'ExportModel(transactionDate: $transactionDate, registers: $registers, components: $components, purposes: $purposes, groups: $groups, members: $members, geolocations: $geolocations, occupation: $occupation, maritalStatus: $maritalStatus, gender: $gender, academicQualification: $academicQualification, remarks: $remarks)';
}


}

/// @nodoc
abstract mixin class _$ExportModelCopyWith<$Res> implements $ExportModelCopyWith<$Res> {
  factory _$ExportModelCopyWith(_ExportModel value, $Res Function(_ExportModel) _then) = __$ExportModelCopyWithImpl;
@override @useResult
$Res call({
 String? transactionDate, List<RegisterModel>? registers, List<ComponentModel>? components, List<PurposeModel>? purposes, List<GroupModel>? groups, List<ExportMemberModel>? members, List<GeoLocationModel>? geolocations, List<Map<String, dynamic>>? occupation, List<Map<String, dynamic>>? maritalStatus, List<Map<String, dynamic>>? gender, List<Map<String, dynamic>>? academicQualification, List<Map<String, dynamic>>? remarks
});




}
/// @nodoc
class __$ExportModelCopyWithImpl<$Res>
    implements _$ExportModelCopyWith<$Res> {
  __$ExportModelCopyWithImpl(this._self, this._then);

  final _ExportModel _self;
  final $Res Function(_ExportModel) _then;

/// Create a copy of ExportModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? transactionDate = freezed,Object? registers = freezed,Object? components = freezed,Object? purposes = freezed,Object? groups = freezed,Object? members = freezed,Object? geolocations = freezed,Object? occupation = freezed,Object? maritalStatus = freezed,Object? gender = freezed,Object? academicQualification = freezed,Object? remarks = freezed,}) {
  return _then(_ExportModel(
transactionDate: freezed == transactionDate ? _self.transactionDate : transactionDate // ignore: cast_nullable_to_non_nullable
as String?,registers: freezed == registers ? _self._registers : registers // ignore: cast_nullable_to_non_nullable
as List<RegisterModel>?,components: freezed == components ? _self._components : components // ignore: cast_nullable_to_non_nullable
as List<ComponentModel>?,purposes: freezed == purposes ? _self._purposes : purposes // ignore: cast_nullable_to_non_nullable
as List<PurposeModel>?,groups: freezed == groups ? _self._groups : groups // ignore: cast_nullable_to_non_nullable
as List<GroupModel>?,members: freezed == members ? _self._members : members // ignore: cast_nullable_to_non_nullable
as List<ExportMemberModel>?,geolocations: freezed == geolocations ? _self._geolocations : geolocations // ignore: cast_nullable_to_non_nullable
as List<GeoLocationModel>?,occupation: freezed == occupation ? _self._occupation : occupation // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>?,maritalStatus: freezed == maritalStatus ? _self._maritalStatus : maritalStatus // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>?,gender: freezed == gender ? _self._gender : gender // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>?,academicQualification: freezed == academicQualification ? _self._academicQualification : academicQualification // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>?,remarks: freezed == remarks ? _self._remarks : remarks // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>?,
  ));
}


}


/// @nodoc
mixin _$GeoLocationModel {

 int get geoLocationId; int get geoLocationType; String get geoLocationCode; String get geoLocationName; int? get parentId; bool get isActive;
/// Create a copy of GeoLocationModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GeoLocationModelCopyWith<GeoLocationModel> get copyWith => _$GeoLocationModelCopyWithImpl<GeoLocationModel>(this as GeoLocationModel, _$identity);

  /// Serializes this GeoLocationModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GeoLocationModel&&(identical(other.geoLocationId, geoLocationId) || other.geoLocationId == geoLocationId)&&(identical(other.geoLocationType, geoLocationType) || other.geoLocationType == geoLocationType)&&(identical(other.geoLocationCode, geoLocationCode) || other.geoLocationCode == geoLocationCode)&&(identical(other.geoLocationName, geoLocationName) || other.geoLocationName == geoLocationName)&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,geoLocationId,geoLocationType,geoLocationCode,geoLocationName,parentId,isActive);

@override
String toString() {
  return 'GeoLocationModel(geoLocationId: $geoLocationId, geoLocationType: $geoLocationType, geoLocationCode: $geoLocationCode, geoLocationName: $geoLocationName, parentId: $parentId, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class $GeoLocationModelCopyWith<$Res>  {
  factory $GeoLocationModelCopyWith(GeoLocationModel value, $Res Function(GeoLocationModel) _then) = _$GeoLocationModelCopyWithImpl;
@useResult
$Res call({
 int geoLocationId, int geoLocationType, String geoLocationCode, String geoLocationName, int? parentId, bool isActive
});




}
/// @nodoc
class _$GeoLocationModelCopyWithImpl<$Res>
    implements $GeoLocationModelCopyWith<$Res> {
  _$GeoLocationModelCopyWithImpl(this._self, this._then);

  final GeoLocationModel _self;
  final $Res Function(GeoLocationModel) _then;

/// Create a copy of GeoLocationModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? geoLocationId = null,Object? geoLocationType = null,Object? geoLocationCode = null,Object? geoLocationName = null,Object? parentId = freezed,Object? isActive = null,}) {
  return _then(_self.copyWith(
geoLocationId: null == geoLocationId ? _self.geoLocationId : geoLocationId // ignore: cast_nullable_to_non_nullable
as int,geoLocationType: null == geoLocationType ? _self.geoLocationType : geoLocationType // ignore: cast_nullable_to_non_nullable
as int,geoLocationCode: null == geoLocationCode ? _self.geoLocationCode : geoLocationCode // ignore: cast_nullable_to_non_nullable
as String,geoLocationName: null == geoLocationName ? _self.geoLocationName : geoLocationName // ignore: cast_nullable_to_non_nullable
as String,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as int?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [GeoLocationModel].
extension GeoLocationModelPatterns on GeoLocationModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GeoLocationModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GeoLocationModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GeoLocationModel value)  $default,){
final _that = this;
switch (_that) {
case _GeoLocationModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GeoLocationModel value)?  $default,){
final _that = this;
switch (_that) {
case _GeoLocationModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int geoLocationId,  int geoLocationType,  String geoLocationCode,  String geoLocationName,  int? parentId,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GeoLocationModel() when $default != null:
return $default(_that.geoLocationId,_that.geoLocationType,_that.geoLocationCode,_that.geoLocationName,_that.parentId,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int geoLocationId,  int geoLocationType,  String geoLocationCode,  String geoLocationName,  int? parentId,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _GeoLocationModel():
return $default(_that.geoLocationId,_that.geoLocationType,_that.geoLocationCode,_that.geoLocationName,_that.parentId,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int geoLocationId,  int geoLocationType,  String geoLocationCode,  String geoLocationName,  int? parentId,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _GeoLocationModel() when $default != null:
return $default(_that.geoLocationId,_that.geoLocationType,_that.geoLocationCode,_that.geoLocationName,_that.parentId,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GeoLocationModel implements GeoLocationModel {
  const _GeoLocationModel({required this.geoLocationId, this.geoLocationType = 0, this.geoLocationCode = '', this.geoLocationName = '', this.parentId, this.isActive = true});
  factory _GeoLocationModel.fromJson(Map<String, dynamic> json) => _$GeoLocationModelFromJson(json);

@override final  int geoLocationId;
@override@JsonKey() final  int geoLocationType;
@override@JsonKey() final  String geoLocationCode;
@override@JsonKey() final  String geoLocationName;
@override final  int? parentId;
@override@JsonKey() final  bool isActive;

/// Create a copy of GeoLocationModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GeoLocationModelCopyWith<_GeoLocationModel> get copyWith => __$GeoLocationModelCopyWithImpl<_GeoLocationModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GeoLocationModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GeoLocationModel&&(identical(other.geoLocationId, geoLocationId) || other.geoLocationId == geoLocationId)&&(identical(other.geoLocationType, geoLocationType) || other.geoLocationType == geoLocationType)&&(identical(other.geoLocationCode, geoLocationCode) || other.geoLocationCode == geoLocationCode)&&(identical(other.geoLocationName, geoLocationName) || other.geoLocationName == geoLocationName)&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,geoLocationId,geoLocationType,geoLocationCode,geoLocationName,parentId,isActive);

@override
String toString() {
  return 'GeoLocationModel(geoLocationId: $geoLocationId, geoLocationType: $geoLocationType, geoLocationCode: $geoLocationCode, geoLocationName: $geoLocationName, parentId: $parentId, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$GeoLocationModelCopyWith<$Res> implements $GeoLocationModelCopyWith<$Res> {
  factory _$GeoLocationModelCopyWith(_GeoLocationModel value, $Res Function(_GeoLocationModel) _then) = __$GeoLocationModelCopyWithImpl;
@override @useResult
$Res call({
 int geoLocationId, int geoLocationType, String geoLocationCode, String geoLocationName, int? parentId, bool isActive
});




}
/// @nodoc
class __$GeoLocationModelCopyWithImpl<$Res>
    implements _$GeoLocationModelCopyWith<$Res> {
  __$GeoLocationModelCopyWithImpl(this._self, this._then);

  final _GeoLocationModel _self;
  final $Res Function(_GeoLocationModel) _then;

/// Create a copy of GeoLocationModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? geoLocationId = null,Object? geoLocationType = null,Object? geoLocationCode = null,Object? geoLocationName = null,Object? parentId = freezed,Object? isActive = null,}) {
  return _then(_GeoLocationModel(
geoLocationId: null == geoLocationId ? _self.geoLocationId : geoLocationId // ignore: cast_nullable_to_non_nullable
as int,geoLocationType: null == geoLocationType ? _self.geoLocationType : geoLocationType // ignore: cast_nullable_to_non_nullable
as int,geoLocationCode: null == geoLocationCode ? _self.geoLocationCode : geoLocationCode // ignore: cast_nullable_to_non_nullable
as String,geoLocationName: null == geoLocationName ? _self.geoLocationName : geoLocationName // ignore: cast_nullable_to_non_nullable
as String,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as int?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$RegisterModel {

 int get registerId;/// Note: the name does **not** encode the id. The live account returns
/// `registerId: 7` named "Reg-05", so neither can be derived from the other.
 String get registerName;
/// Create a copy of RegisterModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RegisterModelCopyWith<RegisterModel> get copyWith => _$RegisterModelCopyWithImpl<RegisterModel>(this as RegisterModel, _$identity);

  /// Serializes this RegisterModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RegisterModel&&(identical(other.registerId, registerId) || other.registerId == registerId)&&(identical(other.registerName, registerName) || other.registerName == registerName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,registerId,registerName);

@override
String toString() {
  return 'RegisterModel(registerId: $registerId, registerName: $registerName)';
}


}

/// @nodoc
abstract mixin class $RegisterModelCopyWith<$Res>  {
  factory $RegisterModelCopyWith(RegisterModel value, $Res Function(RegisterModel) _then) = _$RegisterModelCopyWithImpl;
@useResult
$Res call({
 int registerId, String registerName
});




}
/// @nodoc
class _$RegisterModelCopyWithImpl<$Res>
    implements $RegisterModelCopyWith<$Res> {
  _$RegisterModelCopyWithImpl(this._self, this._then);

  final RegisterModel _self;
  final $Res Function(RegisterModel) _then;

/// Create a copy of RegisterModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? registerId = null,Object? registerName = null,}) {
  return _then(_self.copyWith(
registerId: null == registerId ? _self.registerId : registerId // ignore: cast_nullable_to_non_nullable
as int,registerName: null == registerName ? _self.registerName : registerName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [RegisterModel].
extension RegisterModelPatterns on RegisterModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RegisterModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RegisterModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RegisterModel value)  $default,){
final _that = this;
switch (_that) {
case _RegisterModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RegisterModel value)?  $default,){
final _that = this;
switch (_that) {
case _RegisterModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int registerId,  String registerName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RegisterModel() when $default != null:
return $default(_that.registerId,_that.registerName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int registerId,  String registerName)  $default,) {final _that = this;
switch (_that) {
case _RegisterModel():
return $default(_that.registerId,_that.registerName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int registerId,  String registerName)?  $default,) {final _that = this;
switch (_that) {
case _RegisterModel() when $default != null:
return $default(_that.registerId,_that.registerName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RegisterModel implements RegisterModel {
  const _RegisterModel({required this.registerId, this.registerName = ''});
  factory _RegisterModel.fromJson(Map<String, dynamic> json) => _$RegisterModelFromJson(json);

@override final  int registerId;
/// Note: the name does **not** encode the id. The live account returns
/// `registerId: 7` named "Reg-05", so neither can be derived from the other.
@override@JsonKey() final  String registerName;

/// Create a copy of RegisterModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RegisterModelCopyWith<_RegisterModel> get copyWith => __$RegisterModelCopyWithImpl<_RegisterModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RegisterModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RegisterModel&&(identical(other.registerId, registerId) || other.registerId == registerId)&&(identical(other.registerName, registerName) || other.registerName == registerName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,registerId,registerName);

@override
String toString() {
  return 'RegisterModel(registerId: $registerId, registerName: $registerName)';
}


}

/// @nodoc
abstract mixin class _$RegisterModelCopyWith<$Res> implements $RegisterModelCopyWith<$Res> {
  factory _$RegisterModelCopyWith(_RegisterModel value, $Res Function(_RegisterModel) _then) = __$RegisterModelCopyWithImpl;
@override @useResult
$Res call({
 int registerId, String registerName
});




}
/// @nodoc
class __$RegisterModelCopyWithImpl<$Res>
    implements _$RegisterModelCopyWith<$Res> {
  __$RegisterModelCopyWithImpl(this._self, this._then);

  final _RegisterModel _self;
  final $Res Function(_RegisterModel) _then;

/// Create a copy of RegisterModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? registerId = null,Object? registerName = null,}) {
  return _then(_RegisterModel(
registerId: null == registerId ? _self.registerId : registerId // ignore: cast_nullable_to_non_nullable
as int,registerName: null == registerName ? _self.registerName : registerName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ComponentModel {

 int get componentId; String get componentName;/// Observed: W (weekly), M (monthly), B, S.
 String? get paymentFrequency;/// The band the loan proposal form validates the requested amount against.
/// Both are populated for every component in the live data.
@LenientDouble() double? get minimumLimit;@LenientDouble() double? get maximumLimit;/// Observed: G (group), P (personal).
 String? get loanType;
/// Create a copy of ComponentModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ComponentModelCopyWith<ComponentModel> get copyWith => _$ComponentModelCopyWithImpl<ComponentModel>(this as ComponentModel, _$identity);

  /// Serializes this ComponentModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ComponentModel&&(identical(other.componentId, componentId) || other.componentId == componentId)&&(identical(other.componentName, componentName) || other.componentName == componentName)&&(identical(other.paymentFrequency, paymentFrequency) || other.paymentFrequency == paymentFrequency)&&(identical(other.minimumLimit, minimumLimit) || other.minimumLimit == minimumLimit)&&(identical(other.maximumLimit, maximumLimit) || other.maximumLimit == maximumLimit)&&(identical(other.loanType, loanType) || other.loanType == loanType));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,componentId,componentName,paymentFrequency,minimumLimit,maximumLimit,loanType);

@override
String toString() {
  return 'ComponentModel(componentId: $componentId, componentName: $componentName, paymentFrequency: $paymentFrequency, minimumLimit: $minimumLimit, maximumLimit: $maximumLimit, loanType: $loanType)';
}


}

/// @nodoc
abstract mixin class $ComponentModelCopyWith<$Res>  {
  factory $ComponentModelCopyWith(ComponentModel value, $Res Function(ComponentModel) _then) = _$ComponentModelCopyWithImpl;
@useResult
$Res call({
 int componentId, String componentName, String? paymentFrequency,@LenientDouble() double? minimumLimit,@LenientDouble() double? maximumLimit, String? loanType
});




}
/// @nodoc
class _$ComponentModelCopyWithImpl<$Res>
    implements $ComponentModelCopyWith<$Res> {
  _$ComponentModelCopyWithImpl(this._self, this._then);

  final ComponentModel _self;
  final $Res Function(ComponentModel) _then;

/// Create a copy of ComponentModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? componentId = null,Object? componentName = null,Object? paymentFrequency = freezed,Object? minimumLimit = freezed,Object? maximumLimit = freezed,Object? loanType = freezed,}) {
  return _then(_self.copyWith(
componentId: null == componentId ? _self.componentId : componentId // ignore: cast_nullable_to_non_nullable
as int,componentName: null == componentName ? _self.componentName : componentName // ignore: cast_nullable_to_non_nullable
as String,paymentFrequency: freezed == paymentFrequency ? _self.paymentFrequency : paymentFrequency // ignore: cast_nullable_to_non_nullable
as String?,minimumLimit: freezed == minimumLimit ? _self.minimumLimit : minimumLimit // ignore: cast_nullable_to_non_nullable
as double?,maximumLimit: freezed == maximumLimit ? _self.maximumLimit : maximumLimit // ignore: cast_nullable_to_non_nullable
as double?,loanType: freezed == loanType ? _self.loanType : loanType // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ComponentModel].
extension ComponentModelPatterns on ComponentModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ComponentModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ComponentModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ComponentModel value)  $default,){
final _that = this;
switch (_that) {
case _ComponentModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ComponentModel value)?  $default,){
final _that = this;
switch (_that) {
case _ComponentModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int componentId,  String componentName,  String? paymentFrequency, @LenientDouble()  double? minimumLimit, @LenientDouble()  double? maximumLimit,  String? loanType)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ComponentModel() when $default != null:
return $default(_that.componentId,_that.componentName,_that.paymentFrequency,_that.minimumLimit,_that.maximumLimit,_that.loanType);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int componentId,  String componentName,  String? paymentFrequency, @LenientDouble()  double? minimumLimit, @LenientDouble()  double? maximumLimit,  String? loanType)  $default,) {final _that = this;
switch (_that) {
case _ComponentModel():
return $default(_that.componentId,_that.componentName,_that.paymentFrequency,_that.minimumLimit,_that.maximumLimit,_that.loanType);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int componentId,  String componentName,  String? paymentFrequency, @LenientDouble()  double? minimumLimit, @LenientDouble()  double? maximumLimit,  String? loanType)?  $default,) {final _that = this;
switch (_that) {
case _ComponentModel() when $default != null:
return $default(_that.componentId,_that.componentName,_that.paymentFrequency,_that.minimumLimit,_that.maximumLimit,_that.loanType);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ComponentModel implements ComponentModel {
  const _ComponentModel({required this.componentId, this.componentName = '', this.paymentFrequency, @LenientDouble() this.minimumLimit, @LenientDouble() this.maximumLimit, this.loanType});
  factory _ComponentModel.fromJson(Map<String, dynamic> json) => _$ComponentModelFromJson(json);

@override final  int componentId;
@override@JsonKey() final  String componentName;
/// Observed: W (weekly), M (monthly), B, S.
@override final  String? paymentFrequency;
/// The band the loan proposal form validates the requested amount against.
/// Both are populated for every component in the live data.
@override@LenientDouble() final  double? minimumLimit;
@override@LenientDouble() final  double? maximumLimit;
/// Observed: G (group), P (personal).
@override final  String? loanType;

/// Create a copy of ComponentModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ComponentModelCopyWith<_ComponentModel> get copyWith => __$ComponentModelCopyWithImpl<_ComponentModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ComponentModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ComponentModel&&(identical(other.componentId, componentId) || other.componentId == componentId)&&(identical(other.componentName, componentName) || other.componentName == componentName)&&(identical(other.paymentFrequency, paymentFrequency) || other.paymentFrequency == paymentFrequency)&&(identical(other.minimumLimit, minimumLimit) || other.minimumLimit == minimumLimit)&&(identical(other.maximumLimit, maximumLimit) || other.maximumLimit == maximumLimit)&&(identical(other.loanType, loanType) || other.loanType == loanType));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,componentId,componentName,paymentFrequency,minimumLimit,maximumLimit,loanType);

@override
String toString() {
  return 'ComponentModel(componentId: $componentId, componentName: $componentName, paymentFrequency: $paymentFrequency, minimumLimit: $minimumLimit, maximumLimit: $maximumLimit, loanType: $loanType)';
}


}

/// @nodoc
abstract mixin class _$ComponentModelCopyWith<$Res> implements $ComponentModelCopyWith<$Res> {
  factory _$ComponentModelCopyWith(_ComponentModel value, $Res Function(_ComponentModel) _then) = __$ComponentModelCopyWithImpl;
@override @useResult
$Res call({
 int componentId, String componentName, String? paymentFrequency,@LenientDouble() double? minimumLimit,@LenientDouble() double? maximumLimit, String? loanType
});




}
/// @nodoc
class __$ComponentModelCopyWithImpl<$Res>
    implements _$ComponentModelCopyWith<$Res> {
  __$ComponentModelCopyWithImpl(this._self, this._then);

  final _ComponentModel _self;
  final $Res Function(_ComponentModel) _then;

/// Create a copy of ComponentModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? componentId = null,Object? componentName = null,Object? paymentFrequency = freezed,Object? minimumLimit = freezed,Object? maximumLimit = freezed,Object? loanType = freezed,}) {
  return _then(_ComponentModel(
componentId: null == componentId ? _self.componentId : componentId // ignore: cast_nullable_to_non_nullable
as int,componentName: null == componentName ? _self.componentName : componentName // ignore: cast_nullable_to_non_nullable
as String,paymentFrequency: freezed == paymentFrequency ? _self.paymentFrequency : paymentFrequency // ignore: cast_nullable_to_non_nullable
as String?,minimumLimit: freezed == minimumLimit ? _self.minimumLimit : minimumLimit // ignore: cast_nullable_to_non_nullable
as double?,maximumLimit: freezed == maximumLimit ? _self.maximumLimit : maximumLimit // ignore: cast_nullable_to_non_nullable
as double?,loanType: freezed == loanType ? _self.loanType : loanType // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PurposeModel {

 int get purposeId; String get purposeName;
/// Create a copy of PurposeModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurposeModelCopyWith<PurposeModel> get copyWith => _$PurposeModelCopyWithImpl<PurposeModel>(this as PurposeModel, _$identity);

  /// Serializes this PurposeModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurposeModel&&(identical(other.purposeId, purposeId) || other.purposeId == purposeId)&&(identical(other.purposeName, purposeName) || other.purposeName == purposeName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,purposeId,purposeName);

@override
String toString() {
  return 'PurposeModel(purposeId: $purposeId, purposeName: $purposeName)';
}


}

/// @nodoc
abstract mixin class $PurposeModelCopyWith<$Res>  {
  factory $PurposeModelCopyWith(PurposeModel value, $Res Function(PurposeModel) _then) = _$PurposeModelCopyWithImpl;
@useResult
$Res call({
 int purposeId, String purposeName
});




}
/// @nodoc
class _$PurposeModelCopyWithImpl<$Res>
    implements $PurposeModelCopyWith<$Res> {
  _$PurposeModelCopyWithImpl(this._self, this._then);

  final PurposeModel _self;
  final $Res Function(PurposeModel) _then;

/// Create a copy of PurposeModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? purposeId = null,Object? purposeName = null,}) {
  return _then(_self.copyWith(
purposeId: null == purposeId ? _self.purposeId : purposeId // ignore: cast_nullable_to_non_nullable
as int,purposeName: null == purposeName ? _self.purposeName : purposeName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PurposeModel].
extension PurposeModelPatterns on PurposeModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PurposeModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PurposeModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PurposeModel value)  $default,){
final _that = this;
switch (_that) {
case _PurposeModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PurposeModel value)?  $default,){
final _that = this;
switch (_that) {
case _PurposeModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int purposeId,  String purposeName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PurposeModel() when $default != null:
return $default(_that.purposeId,_that.purposeName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int purposeId,  String purposeName)  $default,) {final _that = this;
switch (_that) {
case _PurposeModel():
return $default(_that.purposeId,_that.purposeName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int purposeId,  String purposeName)?  $default,) {final _that = this;
switch (_that) {
case _PurposeModel() when $default != null:
return $default(_that.purposeId,_that.purposeName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PurposeModel implements PurposeModel {
  const _PurposeModel({required this.purposeId, this.purposeName = ''});
  factory _PurposeModel.fromJson(Map<String, dynamic> json) => _$PurposeModelFromJson(json);

@override final  int purposeId;
@override@JsonKey() final  String purposeName;

/// Create a copy of PurposeModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PurposeModelCopyWith<_PurposeModel> get copyWith => __$PurposeModelCopyWithImpl<_PurposeModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PurposeModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PurposeModel&&(identical(other.purposeId, purposeId) || other.purposeId == purposeId)&&(identical(other.purposeName, purposeName) || other.purposeName == purposeName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,purposeId,purposeName);

@override
String toString() {
  return 'PurposeModel(purposeId: $purposeId, purposeName: $purposeName)';
}


}

/// @nodoc
abstract mixin class _$PurposeModelCopyWith<$Res> implements $PurposeModelCopyWith<$Res> {
  factory _$PurposeModelCopyWith(_PurposeModel value, $Res Function(_PurposeModel) _then) = __$PurposeModelCopyWithImpl;
@override @useResult
$Res call({
 int purposeId, String purposeName
});




}
/// @nodoc
class __$PurposeModelCopyWithImpl<$Res>
    implements _$PurposeModelCopyWith<$Res> {
  __$PurposeModelCopyWithImpl(this._self, this._then);

  final _PurposeModel _self;
  final $Res Function(_PurposeModel) _then;

/// Create a copy of PurposeModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? purposeId = null,Object? purposeName = null,}) {
  return _then(_PurposeModel(
purposeId: null == purposeId ? _self.purposeId : purposeId // ignore: cast_nullable_to_non_nullable
as int,purposeName: null == purposeName ? _self.purposeName : purposeName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$GroupModel {

@LenientRequiredInt() int get groupId; String get groupName;/// Null for 69 of the 70 groups in the live data.
@LenientDouble() double? get latitude;@LenientDouble() double? get longitude;
/// Create a copy of GroupModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupModelCopyWith<GroupModel> get copyWith => _$GroupModelCopyWithImpl<GroupModel>(this as GroupModel, _$identity);

  /// Serializes this GroupModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupModel&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.groupName, groupName) || other.groupName == groupName)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,groupId,groupName,latitude,longitude);

@override
String toString() {
  return 'GroupModel(groupId: $groupId, groupName: $groupName, latitude: $latitude, longitude: $longitude)';
}


}

/// @nodoc
abstract mixin class $GroupModelCopyWith<$Res>  {
  factory $GroupModelCopyWith(GroupModel value, $Res Function(GroupModel) _then) = _$GroupModelCopyWithImpl;
@useResult
$Res call({
@LenientRequiredInt() int groupId, String groupName,@LenientDouble() double? latitude,@LenientDouble() double? longitude
});




}
/// @nodoc
class _$GroupModelCopyWithImpl<$Res>
    implements $GroupModelCopyWith<$Res> {
  _$GroupModelCopyWithImpl(this._self, this._then);

  final GroupModel _self;
  final $Res Function(GroupModel) _then;

/// Create a copy of GroupModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? groupId = null,Object? groupName = null,Object? latitude = freezed,Object? longitude = freezed,}) {
  return _then(_self.copyWith(
groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [GroupModel].
extension GroupModelPatterns on GroupModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GroupModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GroupModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GroupModel value)  $default,){
final _that = this;
switch (_that) {
case _GroupModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GroupModel value)?  $default,){
final _that = this;
switch (_that) {
case _GroupModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@LenientRequiredInt()  int groupId,  String groupName, @LenientDouble()  double? latitude, @LenientDouble()  double? longitude)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GroupModel() when $default != null:
return $default(_that.groupId,_that.groupName,_that.latitude,_that.longitude);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@LenientRequiredInt()  int groupId,  String groupName, @LenientDouble()  double? latitude, @LenientDouble()  double? longitude)  $default,) {final _that = this;
switch (_that) {
case _GroupModel():
return $default(_that.groupId,_that.groupName,_that.latitude,_that.longitude);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@LenientRequiredInt()  int groupId,  String groupName, @LenientDouble()  double? latitude, @LenientDouble()  double? longitude)?  $default,) {final _that = this;
switch (_that) {
case _GroupModel() when $default != null:
return $default(_that.groupId,_that.groupName,_that.latitude,_that.longitude);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GroupModel implements GroupModel {
  const _GroupModel({@LenientRequiredInt() required this.groupId, this.groupName = '', @LenientDouble() this.latitude, @LenientDouble() this.longitude});
  factory _GroupModel.fromJson(Map<String, dynamic> json) => _$GroupModelFromJson(json);

@override@LenientRequiredInt() final  int groupId;
@override@JsonKey() final  String groupName;
/// Null for 69 of the 70 groups in the live data.
@override@LenientDouble() final  double? latitude;
@override@LenientDouble() final  double? longitude;

/// Create a copy of GroupModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupModelCopyWith<_GroupModel> get copyWith => __$GroupModelCopyWithImpl<_GroupModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GroupModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GroupModel&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.groupName, groupName) || other.groupName == groupName)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,groupId,groupName,latitude,longitude);

@override
String toString() {
  return 'GroupModel(groupId: $groupId, groupName: $groupName, latitude: $latitude, longitude: $longitude)';
}


}

/// @nodoc
abstract mixin class _$GroupModelCopyWith<$Res> implements $GroupModelCopyWith<$Res> {
  factory _$GroupModelCopyWith(_GroupModel value, $Res Function(_GroupModel) _then) = __$GroupModelCopyWithImpl;
@override @useResult
$Res call({
@LenientRequiredInt() int groupId, String groupName,@LenientDouble() double? latitude,@LenientDouble() double? longitude
});




}
/// @nodoc
class __$GroupModelCopyWithImpl<$Res>
    implements _$GroupModelCopyWith<$Res> {
  __$GroupModelCopyWithImpl(this._self, this._then);

  final _GroupModel _self;
  final $Res Function(_GroupModel) _then;

/// Create a copy of GroupModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? groupId = null,Object? groupName = null,Object? latitude = freezed,Object? longitude = freezed,}) {
  return _then(_GroupModel(
groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int,groupName: null == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$ExportMemberModel {

 int get memberId; int get groupId; String get memberCode; String get memberName; String? get contactNoOwn; String? get presentAddress;/// Null for all 1,543 members.
@LenientDouble() double? get latitude;@LenientDouble() double? get longitude; int? get showingComponentId;/// Null for at least one member in the live data, so this is not assumed
/// present. The live server sends `generalSaving`; the vendor spec spells
/// it `generalSavings` — either is read.
@JsonKey(readValue: readGeneralSaving) GeneralSavingModel? get generalSaving; List<ExportLoanModel> get loans;/// Empty for every member in every register — the DPS/FDR shape has never
/// been observed. Kept as raw JSON so real data can be captured verbatim
/// the first time it appears, rather than silently dropped by a model that
/// guessed the field names wrong.
 List<Map<String, dynamic>> get termSavings; List<ExportReportModel> get reports;
/// Create a copy of ExportMemberModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportMemberModelCopyWith<ExportMemberModel> get copyWith => _$ExportMemberModelCopyWithImpl<ExportMemberModel>(this as ExportMemberModel, _$identity);

  /// Serializes this ExportMemberModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportMemberModel&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.memberCode, memberCode) || other.memberCode == memberCode)&&(identical(other.memberName, memberName) || other.memberName == memberName)&&(identical(other.contactNoOwn, contactNoOwn) || other.contactNoOwn == contactNoOwn)&&(identical(other.presentAddress, presentAddress) || other.presentAddress == presentAddress)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.showingComponentId, showingComponentId) || other.showingComponentId == showingComponentId)&&(identical(other.generalSaving, generalSaving) || other.generalSaving == generalSaving)&&const DeepCollectionEquality().equals(other.loans, loans)&&const DeepCollectionEquality().equals(other.termSavings, termSavings)&&const DeepCollectionEquality().equals(other.reports, reports));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,memberId,groupId,memberCode,memberName,contactNoOwn,presentAddress,latitude,longitude,showingComponentId,generalSaving,const DeepCollectionEquality().hash(loans),const DeepCollectionEquality().hash(termSavings),const DeepCollectionEquality().hash(reports));

@override
String toString() {
  return 'ExportMemberModel(memberId: $memberId, groupId: $groupId, memberCode: $memberCode, memberName: $memberName, contactNoOwn: $contactNoOwn, presentAddress: $presentAddress, latitude: $latitude, longitude: $longitude, showingComponentId: $showingComponentId, generalSaving: $generalSaving, loans: $loans, termSavings: $termSavings, reports: $reports)';
}


}

/// @nodoc
abstract mixin class $ExportMemberModelCopyWith<$Res>  {
  factory $ExportMemberModelCopyWith(ExportMemberModel value, $Res Function(ExportMemberModel) _then) = _$ExportMemberModelCopyWithImpl;
@useResult
$Res call({
 int memberId, int groupId, String memberCode, String memberName, String? contactNoOwn, String? presentAddress,@LenientDouble() double? latitude,@LenientDouble() double? longitude, int? showingComponentId,@JsonKey(readValue: readGeneralSaving) GeneralSavingModel? generalSaving, List<ExportLoanModel> loans, List<Map<String, dynamic>> termSavings, List<ExportReportModel> reports
});


$GeneralSavingModelCopyWith<$Res>? get generalSaving;

}
/// @nodoc
class _$ExportMemberModelCopyWithImpl<$Res>
    implements $ExportMemberModelCopyWith<$Res> {
  _$ExportMemberModelCopyWithImpl(this._self, this._then);

  final ExportMemberModel _self;
  final $Res Function(ExportMemberModel) _then;

/// Create a copy of ExportMemberModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? memberId = null,Object? groupId = null,Object? memberCode = null,Object? memberName = null,Object? contactNoOwn = freezed,Object? presentAddress = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? showingComponentId = freezed,Object? generalSaving = freezed,Object? loans = null,Object? termSavings = null,Object? reports = null,}) {
  return _then(_self.copyWith(
memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as int,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int,memberCode: null == memberCode ? _self.memberCode : memberCode // ignore: cast_nullable_to_non_nullable
as String,memberName: null == memberName ? _self.memberName : memberName // ignore: cast_nullable_to_non_nullable
as String,contactNoOwn: freezed == contactNoOwn ? _self.contactNoOwn : contactNoOwn // ignore: cast_nullable_to_non_nullable
as String?,presentAddress: freezed == presentAddress ? _self.presentAddress : presentAddress // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,showingComponentId: freezed == showingComponentId ? _self.showingComponentId : showingComponentId // ignore: cast_nullable_to_non_nullable
as int?,generalSaving: freezed == generalSaving ? _self.generalSaving : generalSaving // ignore: cast_nullable_to_non_nullable
as GeneralSavingModel?,loans: null == loans ? _self.loans : loans // ignore: cast_nullable_to_non_nullable
as List<ExportLoanModel>,termSavings: null == termSavings ? _self.termSavings : termSavings // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,reports: null == reports ? _self.reports : reports // ignore: cast_nullable_to_non_nullable
as List<ExportReportModel>,
  ));
}
/// Create a copy of ExportMemberModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeneralSavingModelCopyWith<$Res>? get generalSaving {
    if (_self.generalSaving == null) {
    return null;
  }

  return $GeneralSavingModelCopyWith<$Res>(_self.generalSaving!, (value) {
    return _then(_self.copyWith(generalSaving: value));
  });
}
}


/// Adds pattern-matching-related methods to [ExportMemberModel].
extension ExportMemberModelPatterns on ExportMemberModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExportMemberModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExportMemberModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExportMemberModel value)  $default,){
final _that = this;
switch (_that) {
case _ExportMemberModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExportMemberModel value)?  $default,){
final _that = this;
switch (_that) {
case _ExportMemberModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int memberId,  int groupId,  String memberCode,  String memberName,  String? contactNoOwn,  String? presentAddress, @LenientDouble()  double? latitude, @LenientDouble()  double? longitude,  int? showingComponentId, @JsonKey(readValue: readGeneralSaving)  GeneralSavingModel? generalSaving,  List<ExportLoanModel> loans,  List<Map<String, dynamic>> termSavings,  List<ExportReportModel> reports)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExportMemberModel() when $default != null:
return $default(_that.memberId,_that.groupId,_that.memberCode,_that.memberName,_that.contactNoOwn,_that.presentAddress,_that.latitude,_that.longitude,_that.showingComponentId,_that.generalSaving,_that.loans,_that.termSavings,_that.reports);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int memberId,  int groupId,  String memberCode,  String memberName,  String? contactNoOwn,  String? presentAddress, @LenientDouble()  double? latitude, @LenientDouble()  double? longitude,  int? showingComponentId, @JsonKey(readValue: readGeneralSaving)  GeneralSavingModel? generalSaving,  List<ExportLoanModel> loans,  List<Map<String, dynamic>> termSavings,  List<ExportReportModel> reports)  $default,) {final _that = this;
switch (_that) {
case _ExportMemberModel():
return $default(_that.memberId,_that.groupId,_that.memberCode,_that.memberName,_that.contactNoOwn,_that.presentAddress,_that.latitude,_that.longitude,_that.showingComponentId,_that.generalSaving,_that.loans,_that.termSavings,_that.reports);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int memberId,  int groupId,  String memberCode,  String memberName,  String? contactNoOwn,  String? presentAddress, @LenientDouble()  double? latitude, @LenientDouble()  double? longitude,  int? showingComponentId, @JsonKey(readValue: readGeneralSaving)  GeneralSavingModel? generalSaving,  List<ExportLoanModel> loans,  List<Map<String, dynamic>> termSavings,  List<ExportReportModel> reports)?  $default,) {final _that = this;
switch (_that) {
case _ExportMemberModel() when $default != null:
return $default(_that.memberId,_that.groupId,_that.memberCode,_that.memberName,_that.contactNoOwn,_that.presentAddress,_that.latitude,_that.longitude,_that.showingComponentId,_that.generalSaving,_that.loans,_that.termSavings,_that.reports);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExportMemberModel implements ExportMemberModel {
  const _ExportMemberModel({required this.memberId, required this.groupId, this.memberCode = '', this.memberName = '', this.contactNoOwn, this.presentAddress, @LenientDouble() this.latitude, @LenientDouble() this.longitude, this.showingComponentId, @JsonKey(readValue: readGeneralSaving) this.generalSaving, final  List<ExportLoanModel> loans = const <ExportLoanModel>[], final  List<Map<String, dynamic>> termSavings = const <Map<String, dynamic>>[], final  List<ExportReportModel> reports = const <ExportReportModel>[]}): _loans = loans,_termSavings = termSavings,_reports = reports;
  factory _ExportMemberModel.fromJson(Map<String, dynamic> json) => _$ExportMemberModelFromJson(json);

@override final  int memberId;
@override final  int groupId;
@override@JsonKey() final  String memberCode;
@override@JsonKey() final  String memberName;
@override final  String? contactNoOwn;
@override final  String? presentAddress;
/// Null for all 1,543 members.
@override@LenientDouble() final  double? latitude;
@override@LenientDouble() final  double? longitude;
@override final  int? showingComponentId;
/// Null for at least one member in the live data, so this is not assumed
/// present. The live server sends `generalSaving`; the vendor spec spells
/// it `generalSavings` — either is read.
@override@JsonKey(readValue: readGeneralSaving) final  GeneralSavingModel? generalSaving;
 final  List<ExportLoanModel> _loans;
@override@JsonKey() List<ExportLoanModel> get loans {
  if (_loans is EqualUnmodifiableListView) return _loans;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_loans);
}

/// Empty for every member in every register — the DPS/FDR shape has never
/// been observed. Kept as raw JSON so real data can be captured verbatim
/// the first time it appears, rather than silently dropped by a model that
/// guessed the field names wrong.
 final  List<Map<String, dynamic>> _termSavings;
/// Empty for every member in every register — the DPS/FDR shape has never
/// been observed. Kept as raw JSON so real data can be captured verbatim
/// the first time it appears, rather than silently dropped by a model that
/// guessed the field names wrong.
@override@JsonKey() List<Map<String, dynamic>> get termSavings {
  if (_termSavings is EqualUnmodifiableListView) return _termSavings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_termSavings);
}

 final  List<ExportReportModel> _reports;
@override@JsonKey() List<ExportReportModel> get reports {
  if (_reports is EqualUnmodifiableListView) return _reports;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reports);
}


/// Create a copy of ExportMemberModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExportMemberModelCopyWith<_ExportMemberModel> get copyWith => __$ExportMemberModelCopyWithImpl<_ExportMemberModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExportMemberModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExportMemberModel&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.memberCode, memberCode) || other.memberCode == memberCode)&&(identical(other.memberName, memberName) || other.memberName == memberName)&&(identical(other.contactNoOwn, contactNoOwn) || other.contactNoOwn == contactNoOwn)&&(identical(other.presentAddress, presentAddress) || other.presentAddress == presentAddress)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.showingComponentId, showingComponentId) || other.showingComponentId == showingComponentId)&&(identical(other.generalSaving, generalSaving) || other.generalSaving == generalSaving)&&const DeepCollectionEquality().equals(other._loans, _loans)&&const DeepCollectionEquality().equals(other._termSavings, _termSavings)&&const DeepCollectionEquality().equals(other._reports, _reports));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,memberId,groupId,memberCode,memberName,contactNoOwn,presentAddress,latitude,longitude,showingComponentId,generalSaving,const DeepCollectionEquality().hash(_loans),const DeepCollectionEquality().hash(_termSavings),const DeepCollectionEquality().hash(_reports));

@override
String toString() {
  return 'ExportMemberModel(memberId: $memberId, groupId: $groupId, memberCode: $memberCode, memberName: $memberName, contactNoOwn: $contactNoOwn, presentAddress: $presentAddress, latitude: $latitude, longitude: $longitude, showingComponentId: $showingComponentId, generalSaving: $generalSaving, loans: $loans, termSavings: $termSavings, reports: $reports)';
}


}

/// @nodoc
abstract mixin class _$ExportMemberModelCopyWith<$Res> implements $ExportMemberModelCopyWith<$Res> {
  factory _$ExportMemberModelCopyWith(_ExportMemberModel value, $Res Function(_ExportMemberModel) _then) = __$ExportMemberModelCopyWithImpl;
@override @useResult
$Res call({
 int memberId, int groupId, String memberCode, String memberName, String? contactNoOwn, String? presentAddress,@LenientDouble() double? latitude,@LenientDouble() double? longitude, int? showingComponentId,@JsonKey(readValue: readGeneralSaving) GeneralSavingModel? generalSaving, List<ExportLoanModel> loans, List<Map<String, dynamic>> termSavings, List<ExportReportModel> reports
});


@override $GeneralSavingModelCopyWith<$Res>? get generalSaving;

}
/// @nodoc
class __$ExportMemberModelCopyWithImpl<$Res>
    implements _$ExportMemberModelCopyWith<$Res> {
  __$ExportMemberModelCopyWithImpl(this._self, this._then);

  final _ExportMemberModel _self;
  final $Res Function(_ExportMemberModel) _then;

/// Create a copy of ExportMemberModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? memberId = null,Object? groupId = null,Object? memberCode = null,Object? memberName = null,Object? contactNoOwn = freezed,Object? presentAddress = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? showingComponentId = freezed,Object? generalSaving = freezed,Object? loans = null,Object? termSavings = null,Object? reports = null,}) {
  return _then(_ExportMemberModel(
memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as int,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as int,memberCode: null == memberCode ? _self.memberCode : memberCode // ignore: cast_nullable_to_non_nullable
as String,memberName: null == memberName ? _self.memberName : memberName // ignore: cast_nullable_to_non_nullable
as String,contactNoOwn: freezed == contactNoOwn ? _self.contactNoOwn : contactNoOwn // ignore: cast_nullable_to_non_nullable
as String?,presentAddress: freezed == presentAddress ? _self.presentAddress : presentAddress // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,showingComponentId: freezed == showingComponentId ? _self.showingComponentId : showingComponentId // ignore: cast_nullable_to_non_nullable
as int?,generalSaving: freezed == generalSaving ? _self.generalSaving : generalSaving // ignore: cast_nullable_to_non_nullable
as GeneralSavingModel?,loans: null == loans ? _self._loans : loans // ignore: cast_nullable_to_non_nullable
as List<ExportLoanModel>,termSavings: null == termSavings ? _self._termSavings : termSavings // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,reports: null == reports ? _self._reports : reports // ignore: cast_nullable_to_non_nullable
as List<ExportReportModel>,
  ));
}

/// Create a copy of ExportMemberModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeneralSavingModelCopyWith<$Res>? get generalSaving {
    if (_self.generalSaving == null) {
    return null;
  }

  return $GeneralSavingModelCopyWith<$Res>(_self.generalSaving!, (value) {
    return _then(_self.copyWith(generalSaving: value));
  });
}
}


/// @nodoc
mixin _$GeneralSavingModel {

 int? get compulsorySummaryId;@LenientDouble() double? get compulsoryAmount; int? get voluntarySummaryId;@LenientDouble() double? get voluntaryAmount;
/// Create a copy of GeneralSavingModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GeneralSavingModelCopyWith<GeneralSavingModel> get copyWith => _$GeneralSavingModelCopyWithImpl<GeneralSavingModel>(this as GeneralSavingModel, _$identity);

  /// Serializes this GeneralSavingModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GeneralSavingModel&&(identical(other.compulsorySummaryId, compulsorySummaryId) || other.compulsorySummaryId == compulsorySummaryId)&&(identical(other.compulsoryAmount, compulsoryAmount) || other.compulsoryAmount == compulsoryAmount)&&(identical(other.voluntarySummaryId, voluntarySummaryId) || other.voluntarySummaryId == voluntarySummaryId)&&(identical(other.voluntaryAmount, voluntaryAmount) || other.voluntaryAmount == voluntaryAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,compulsorySummaryId,compulsoryAmount,voluntarySummaryId,voluntaryAmount);

@override
String toString() {
  return 'GeneralSavingModel(compulsorySummaryId: $compulsorySummaryId, compulsoryAmount: $compulsoryAmount, voluntarySummaryId: $voluntarySummaryId, voluntaryAmount: $voluntaryAmount)';
}


}

/// @nodoc
abstract mixin class $GeneralSavingModelCopyWith<$Res>  {
  factory $GeneralSavingModelCopyWith(GeneralSavingModel value, $Res Function(GeneralSavingModel) _then) = _$GeneralSavingModelCopyWithImpl;
@useResult
$Res call({
 int? compulsorySummaryId,@LenientDouble() double? compulsoryAmount, int? voluntarySummaryId,@LenientDouble() double? voluntaryAmount
});




}
/// @nodoc
class _$GeneralSavingModelCopyWithImpl<$Res>
    implements $GeneralSavingModelCopyWith<$Res> {
  _$GeneralSavingModelCopyWithImpl(this._self, this._then);

  final GeneralSavingModel _self;
  final $Res Function(GeneralSavingModel) _then;

/// Create a copy of GeneralSavingModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? compulsorySummaryId = freezed,Object? compulsoryAmount = freezed,Object? voluntarySummaryId = freezed,Object? voluntaryAmount = freezed,}) {
  return _then(_self.copyWith(
compulsorySummaryId: freezed == compulsorySummaryId ? _self.compulsorySummaryId : compulsorySummaryId // ignore: cast_nullable_to_non_nullable
as int?,compulsoryAmount: freezed == compulsoryAmount ? _self.compulsoryAmount : compulsoryAmount // ignore: cast_nullable_to_non_nullable
as double?,voluntarySummaryId: freezed == voluntarySummaryId ? _self.voluntarySummaryId : voluntarySummaryId // ignore: cast_nullable_to_non_nullable
as int?,voluntaryAmount: freezed == voluntaryAmount ? _self.voluntaryAmount : voluntaryAmount // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [GeneralSavingModel].
extension GeneralSavingModelPatterns on GeneralSavingModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GeneralSavingModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GeneralSavingModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GeneralSavingModel value)  $default,){
final _that = this;
switch (_that) {
case _GeneralSavingModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GeneralSavingModel value)?  $default,){
final _that = this;
switch (_that) {
case _GeneralSavingModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? compulsorySummaryId, @LenientDouble()  double? compulsoryAmount,  int? voluntarySummaryId, @LenientDouble()  double? voluntaryAmount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GeneralSavingModel() when $default != null:
return $default(_that.compulsorySummaryId,_that.compulsoryAmount,_that.voluntarySummaryId,_that.voluntaryAmount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? compulsorySummaryId, @LenientDouble()  double? compulsoryAmount,  int? voluntarySummaryId, @LenientDouble()  double? voluntaryAmount)  $default,) {final _that = this;
switch (_that) {
case _GeneralSavingModel():
return $default(_that.compulsorySummaryId,_that.compulsoryAmount,_that.voluntarySummaryId,_that.voluntaryAmount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? compulsorySummaryId, @LenientDouble()  double? compulsoryAmount,  int? voluntarySummaryId, @LenientDouble()  double? voluntaryAmount)?  $default,) {final _that = this;
switch (_that) {
case _GeneralSavingModel() when $default != null:
return $default(_that.compulsorySummaryId,_that.compulsoryAmount,_that.voluntarySummaryId,_that.voluntaryAmount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GeneralSavingModel implements GeneralSavingModel {
  const _GeneralSavingModel({this.compulsorySummaryId, @LenientDouble() this.compulsoryAmount, this.voluntarySummaryId, @LenientDouble() this.voluntaryAmount});
  factory _GeneralSavingModel.fromJson(Map<String, dynamic> json) => _$GeneralSavingModelFromJson(json);

@override final  int? compulsorySummaryId;
@override@LenientDouble() final  double? compulsoryAmount;
@override final  int? voluntarySummaryId;
@override@LenientDouble() final  double? voluntaryAmount;

/// Create a copy of GeneralSavingModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GeneralSavingModelCopyWith<_GeneralSavingModel> get copyWith => __$GeneralSavingModelCopyWithImpl<_GeneralSavingModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GeneralSavingModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GeneralSavingModel&&(identical(other.compulsorySummaryId, compulsorySummaryId) || other.compulsorySummaryId == compulsorySummaryId)&&(identical(other.compulsoryAmount, compulsoryAmount) || other.compulsoryAmount == compulsoryAmount)&&(identical(other.voluntarySummaryId, voluntarySummaryId) || other.voluntarySummaryId == voluntarySummaryId)&&(identical(other.voluntaryAmount, voluntaryAmount) || other.voluntaryAmount == voluntaryAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,compulsorySummaryId,compulsoryAmount,voluntarySummaryId,voluntaryAmount);

@override
String toString() {
  return 'GeneralSavingModel(compulsorySummaryId: $compulsorySummaryId, compulsoryAmount: $compulsoryAmount, voluntarySummaryId: $voluntarySummaryId, voluntaryAmount: $voluntaryAmount)';
}


}

/// @nodoc
abstract mixin class _$GeneralSavingModelCopyWith<$Res> implements $GeneralSavingModelCopyWith<$Res> {
  factory _$GeneralSavingModelCopyWith(_GeneralSavingModel value, $Res Function(_GeneralSavingModel) _then) = __$GeneralSavingModelCopyWithImpl;
@override @useResult
$Res call({
 int? compulsorySummaryId,@LenientDouble() double? compulsoryAmount, int? voluntarySummaryId,@LenientDouble() double? voluntaryAmount
});




}
/// @nodoc
class __$GeneralSavingModelCopyWithImpl<$Res>
    implements _$GeneralSavingModelCopyWith<$Res> {
  __$GeneralSavingModelCopyWithImpl(this._self, this._then);

  final _GeneralSavingModel _self;
  final $Res Function(_GeneralSavingModel) _then;

/// Create a copy of GeneralSavingModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? compulsorySummaryId = freezed,Object? compulsoryAmount = freezed,Object? voluntarySummaryId = freezed,Object? voluntaryAmount = freezed,}) {
  return _then(_GeneralSavingModel(
compulsorySummaryId: freezed == compulsorySummaryId ? _self.compulsorySummaryId : compulsorySummaryId // ignore: cast_nullable_to_non_nullable
as int?,compulsoryAmount: freezed == compulsoryAmount ? _self.compulsoryAmount : compulsoryAmount // ignore: cast_nullable_to_non_nullable
as double?,voluntarySummaryId: freezed == voluntarySummaryId ? _self.voluntarySummaryId : voluntarySummaryId // ignore: cast_nullable_to_non_nullable
as int?,voluntaryAmount: freezed == voluntaryAmount ? _self.voluntaryAmount : voluntaryAmount // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$ExportLoanModel {

 int get summaryId; int get loanComponentId;/// Pre-formatted label, e.g. `G - 282.1 - Agrosor-TI46I7D`.
 String get component;/// Always present in the live data, and **may be negative** — a member who
/// has overpaid carries a credit (one sits at -2000). The collection UI
/// must not treat that as an amount to collect.
@LenientRequiredDouble() double get due;/// The instalment expected this cycle — what the collection box is
/// pre-filled with. Null for 95% of loans in the live data. Sent as
/// `target` by the live server, `Target` in the vendor spec; either is read.
@JsonKey(readValue: readEitherCase)@LenientDouble() double? get target;/// What settles the loan early — the rebate box's pre-fill. Null for 82%
/// of loans. `realizableAmount` live, `RealizableAmount` in the spec.
@JsonKey(readValue: readEitherCase)@LenientDouble() double? get realizableAmount;
/// Create a copy of ExportLoanModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportLoanModelCopyWith<ExportLoanModel> get copyWith => _$ExportLoanModelCopyWithImpl<ExportLoanModel>(this as ExportLoanModel, _$identity);

  /// Serializes this ExportLoanModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportLoanModel&&(identical(other.summaryId, summaryId) || other.summaryId == summaryId)&&(identical(other.loanComponentId, loanComponentId) || other.loanComponentId == loanComponentId)&&(identical(other.component, component) || other.component == component)&&(identical(other.due, due) || other.due == due)&&(identical(other.target, target) || other.target == target)&&(identical(other.realizableAmount, realizableAmount) || other.realizableAmount == realizableAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,summaryId,loanComponentId,component,due,target,realizableAmount);

@override
String toString() {
  return 'ExportLoanModel(summaryId: $summaryId, loanComponentId: $loanComponentId, component: $component, due: $due, target: $target, realizableAmount: $realizableAmount)';
}


}

/// @nodoc
abstract mixin class $ExportLoanModelCopyWith<$Res>  {
  factory $ExportLoanModelCopyWith(ExportLoanModel value, $Res Function(ExportLoanModel) _then) = _$ExportLoanModelCopyWithImpl;
@useResult
$Res call({
 int summaryId, int loanComponentId, String component,@LenientRequiredDouble() double due,@JsonKey(readValue: readEitherCase)@LenientDouble() double? target,@JsonKey(readValue: readEitherCase)@LenientDouble() double? realizableAmount
});




}
/// @nodoc
class _$ExportLoanModelCopyWithImpl<$Res>
    implements $ExportLoanModelCopyWith<$Res> {
  _$ExportLoanModelCopyWithImpl(this._self, this._then);

  final ExportLoanModel _self;
  final $Res Function(ExportLoanModel) _then;

/// Create a copy of ExportLoanModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? summaryId = null,Object? loanComponentId = null,Object? component = null,Object? due = null,Object? target = freezed,Object? realizableAmount = freezed,}) {
  return _then(_self.copyWith(
summaryId: null == summaryId ? _self.summaryId : summaryId // ignore: cast_nullable_to_non_nullable
as int,loanComponentId: null == loanComponentId ? _self.loanComponentId : loanComponentId // ignore: cast_nullable_to_non_nullable
as int,component: null == component ? _self.component : component // ignore: cast_nullable_to_non_nullable
as String,due: null == due ? _self.due : due // ignore: cast_nullable_to_non_nullable
as double,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as double?,realizableAmount: freezed == realizableAmount ? _self.realizableAmount : realizableAmount // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [ExportLoanModel].
extension ExportLoanModelPatterns on ExportLoanModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExportLoanModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExportLoanModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExportLoanModel value)  $default,){
final _that = this;
switch (_that) {
case _ExportLoanModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExportLoanModel value)?  $default,){
final _that = this;
switch (_that) {
case _ExportLoanModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int summaryId,  int loanComponentId,  String component, @LenientRequiredDouble()  double due, @JsonKey(readValue: readEitherCase)@LenientDouble()  double? target, @JsonKey(readValue: readEitherCase)@LenientDouble()  double? realizableAmount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExportLoanModel() when $default != null:
return $default(_that.summaryId,_that.loanComponentId,_that.component,_that.due,_that.target,_that.realizableAmount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int summaryId,  int loanComponentId,  String component, @LenientRequiredDouble()  double due, @JsonKey(readValue: readEitherCase)@LenientDouble()  double? target, @JsonKey(readValue: readEitherCase)@LenientDouble()  double? realizableAmount)  $default,) {final _that = this;
switch (_that) {
case _ExportLoanModel():
return $default(_that.summaryId,_that.loanComponentId,_that.component,_that.due,_that.target,_that.realizableAmount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int summaryId,  int loanComponentId,  String component, @LenientRequiredDouble()  double due, @JsonKey(readValue: readEitherCase)@LenientDouble()  double? target, @JsonKey(readValue: readEitherCase)@LenientDouble()  double? realizableAmount)?  $default,) {final _that = this;
switch (_that) {
case _ExportLoanModel() when $default != null:
return $default(_that.summaryId,_that.loanComponentId,_that.component,_that.due,_that.target,_that.realizableAmount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExportLoanModel implements ExportLoanModel {
  const _ExportLoanModel({required this.summaryId, required this.loanComponentId, this.component = '', @LenientRequiredDouble() this.due = 0, @JsonKey(readValue: readEitherCase)@LenientDouble() this.target, @JsonKey(readValue: readEitherCase)@LenientDouble() this.realizableAmount});
  factory _ExportLoanModel.fromJson(Map<String, dynamic> json) => _$ExportLoanModelFromJson(json);

@override final  int summaryId;
@override final  int loanComponentId;
/// Pre-formatted label, e.g. `G - 282.1 - Agrosor-TI46I7D`.
@override@JsonKey() final  String component;
/// Always present in the live data, and **may be negative** — a member who
/// has overpaid carries a credit (one sits at -2000). The collection UI
/// must not treat that as an amount to collect.
@override@JsonKey()@LenientRequiredDouble() final  double due;
/// The instalment expected this cycle — what the collection box is
/// pre-filled with. Null for 95% of loans in the live data. Sent as
/// `target` by the live server, `Target` in the vendor spec; either is read.
@override@JsonKey(readValue: readEitherCase)@LenientDouble() final  double? target;
/// What settles the loan early — the rebate box's pre-fill. Null for 82%
/// of loans. `realizableAmount` live, `RealizableAmount` in the spec.
@override@JsonKey(readValue: readEitherCase)@LenientDouble() final  double? realizableAmount;

/// Create a copy of ExportLoanModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExportLoanModelCopyWith<_ExportLoanModel> get copyWith => __$ExportLoanModelCopyWithImpl<_ExportLoanModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExportLoanModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExportLoanModel&&(identical(other.summaryId, summaryId) || other.summaryId == summaryId)&&(identical(other.loanComponentId, loanComponentId) || other.loanComponentId == loanComponentId)&&(identical(other.component, component) || other.component == component)&&(identical(other.due, due) || other.due == due)&&(identical(other.target, target) || other.target == target)&&(identical(other.realizableAmount, realizableAmount) || other.realizableAmount == realizableAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,summaryId,loanComponentId,component,due,target,realizableAmount);

@override
String toString() {
  return 'ExportLoanModel(summaryId: $summaryId, loanComponentId: $loanComponentId, component: $component, due: $due, target: $target, realizableAmount: $realizableAmount)';
}


}

/// @nodoc
abstract mixin class _$ExportLoanModelCopyWith<$Res> implements $ExportLoanModelCopyWith<$Res> {
  factory _$ExportLoanModelCopyWith(_ExportLoanModel value, $Res Function(_ExportLoanModel) _then) = __$ExportLoanModelCopyWithImpl;
@override @useResult
$Res call({
 int summaryId, int loanComponentId, String component,@LenientRequiredDouble() double due,@JsonKey(readValue: readEitherCase)@LenientDouble() double? target,@JsonKey(readValue: readEitherCase)@LenientDouble() double? realizableAmount
});




}
/// @nodoc
class __$ExportLoanModelCopyWithImpl<$Res>
    implements _$ExportLoanModelCopyWith<$Res> {
  __$ExportLoanModelCopyWithImpl(this._self, this._then);

  final _ExportLoanModel _self;
  final $Res Function(_ExportLoanModel) _then;

/// Create a copy of ExportLoanModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? summaryId = null,Object? loanComponentId = null,Object? component = null,Object? due = null,Object? target = freezed,Object? realizableAmount = freezed,}) {
  return _then(_ExportLoanModel(
summaryId: null == summaryId ? _self.summaryId : summaryId // ignore: cast_nullable_to_non_nullable
as int,loanComponentId: null == loanComponentId ? _self.loanComponentId : loanComponentId // ignore: cast_nullable_to_non_nullable
as int,component: null == component ? _self.component : component // ignore: cast_nullable_to_non_nullable
as String,due: null == due ? _self.due : due // ignore: cast_nullable_to_non_nullable
as double,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as double?,realizableAmount: freezed == realizableAmount ? _self.realizableAmount : realizableAmount // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$ExportReportModel {

 String? get date;@LenientDouble() double? get receipt;@LenientDouble() double? get payment; String? get loanNo; String? get disburseDate;@LenientDouble() double? get disbursePrinciple;@LenientDouble() double? get disburseServiceCharge;@LenientDouble() double? get principalRepayment;@LenientDouble() double? get serviceChargeRepayment;@LenientDouble() double? get installment;@LenientDouble() double? get principalAmount;@LenientDouble() double? get serviceCharge;
/// Create a copy of ExportReportModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportReportModelCopyWith<ExportReportModel> get copyWith => _$ExportReportModelCopyWithImpl<ExportReportModel>(this as ExportReportModel, _$identity);

  /// Serializes this ExportReportModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportReportModel&&(identical(other.date, date) || other.date == date)&&(identical(other.receipt, receipt) || other.receipt == receipt)&&(identical(other.payment, payment) || other.payment == payment)&&(identical(other.loanNo, loanNo) || other.loanNo == loanNo)&&(identical(other.disburseDate, disburseDate) || other.disburseDate == disburseDate)&&(identical(other.disbursePrinciple, disbursePrinciple) || other.disbursePrinciple == disbursePrinciple)&&(identical(other.disburseServiceCharge, disburseServiceCharge) || other.disburseServiceCharge == disburseServiceCharge)&&(identical(other.principalRepayment, principalRepayment) || other.principalRepayment == principalRepayment)&&(identical(other.serviceChargeRepayment, serviceChargeRepayment) || other.serviceChargeRepayment == serviceChargeRepayment)&&(identical(other.installment, installment) || other.installment == installment)&&(identical(other.principalAmount, principalAmount) || other.principalAmount == principalAmount)&&(identical(other.serviceCharge, serviceCharge) || other.serviceCharge == serviceCharge));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,date,receipt,payment,loanNo,disburseDate,disbursePrinciple,disburseServiceCharge,principalRepayment,serviceChargeRepayment,installment,principalAmount,serviceCharge);

@override
String toString() {
  return 'ExportReportModel(date: $date, receipt: $receipt, payment: $payment, loanNo: $loanNo, disburseDate: $disburseDate, disbursePrinciple: $disbursePrinciple, disburseServiceCharge: $disburseServiceCharge, principalRepayment: $principalRepayment, serviceChargeRepayment: $serviceChargeRepayment, installment: $installment, principalAmount: $principalAmount, serviceCharge: $serviceCharge)';
}


}

/// @nodoc
abstract mixin class $ExportReportModelCopyWith<$Res>  {
  factory $ExportReportModelCopyWith(ExportReportModel value, $Res Function(ExportReportModel) _then) = _$ExportReportModelCopyWithImpl;
@useResult
$Res call({
 String? date,@LenientDouble() double? receipt,@LenientDouble() double? payment, String? loanNo, String? disburseDate,@LenientDouble() double? disbursePrinciple,@LenientDouble() double? disburseServiceCharge,@LenientDouble() double? principalRepayment,@LenientDouble() double? serviceChargeRepayment,@LenientDouble() double? installment,@LenientDouble() double? principalAmount,@LenientDouble() double? serviceCharge
});




}
/// @nodoc
class _$ExportReportModelCopyWithImpl<$Res>
    implements $ExportReportModelCopyWith<$Res> {
  _$ExportReportModelCopyWithImpl(this._self, this._then);

  final ExportReportModel _self;
  final $Res Function(ExportReportModel) _then;

/// Create a copy of ExportReportModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = freezed,Object? receipt = freezed,Object? payment = freezed,Object? loanNo = freezed,Object? disburseDate = freezed,Object? disbursePrinciple = freezed,Object? disburseServiceCharge = freezed,Object? principalRepayment = freezed,Object? serviceChargeRepayment = freezed,Object? installment = freezed,Object? principalAmount = freezed,Object? serviceCharge = freezed,}) {
  return _then(_self.copyWith(
date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String?,receipt: freezed == receipt ? _self.receipt : receipt // ignore: cast_nullable_to_non_nullable
as double?,payment: freezed == payment ? _self.payment : payment // ignore: cast_nullable_to_non_nullable
as double?,loanNo: freezed == loanNo ? _self.loanNo : loanNo // ignore: cast_nullable_to_non_nullable
as String?,disburseDate: freezed == disburseDate ? _self.disburseDate : disburseDate // ignore: cast_nullable_to_non_nullable
as String?,disbursePrinciple: freezed == disbursePrinciple ? _self.disbursePrinciple : disbursePrinciple // ignore: cast_nullable_to_non_nullable
as double?,disburseServiceCharge: freezed == disburseServiceCharge ? _self.disburseServiceCharge : disburseServiceCharge // ignore: cast_nullable_to_non_nullable
as double?,principalRepayment: freezed == principalRepayment ? _self.principalRepayment : principalRepayment // ignore: cast_nullable_to_non_nullable
as double?,serviceChargeRepayment: freezed == serviceChargeRepayment ? _self.serviceChargeRepayment : serviceChargeRepayment // ignore: cast_nullable_to_non_nullable
as double?,installment: freezed == installment ? _self.installment : installment // ignore: cast_nullable_to_non_nullable
as double?,principalAmount: freezed == principalAmount ? _self.principalAmount : principalAmount // ignore: cast_nullable_to_non_nullable
as double?,serviceCharge: freezed == serviceCharge ? _self.serviceCharge : serviceCharge // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [ExportReportModel].
extension ExportReportModelPatterns on ExportReportModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExportReportModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExportReportModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExportReportModel value)  $default,){
final _that = this;
switch (_that) {
case _ExportReportModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExportReportModel value)?  $default,){
final _that = this;
switch (_that) {
case _ExportReportModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? date, @LenientDouble()  double? receipt, @LenientDouble()  double? payment,  String? loanNo,  String? disburseDate, @LenientDouble()  double? disbursePrinciple, @LenientDouble()  double? disburseServiceCharge, @LenientDouble()  double? principalRepayment, @LenientDouble()  double? serviceChargeRepayment, @LenientDouble()  double? installment, @LenientDouble()  double? principalAmount, @LenientDouble()  double? serviceCharge)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExportReportModel() when $default != null:
return $default(_that.date,_that.receipt,_that.payment,_that.loanNo,_that.disburseDate,_that.disbursePrinciple,_that.disburseServiceCharge,_that.principalRepayment,_that.serviceChargeRepayment,_that.installment,_that.principalAmount,_that.serviceCharge);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? date, @LenientDouble()  double? receipt, @LenientDouble()  double? payment,  String? loanNo,  String? disburseDate, @LenientDouble()  double? disbursePrinciple, @LenientDouble()  double? disburseServiceCharge, @LenientDouble()  double? principalRepayment, @LenientDouble()  double? serviceChargeRepayment, @LenientDouble()  double? installment, @LenientDouble()  double? principalAmount, @LenientDouble()  double? serviceCharge)  $default,) {final _that = this;
switch (_that) {
case _ExportReportModel():
return $default(_that.date,_that.receipt,_that.payment,_that.loanNo,_that.disburseDate,_that.disbursePrinciple,_that.disburseServiceCharge,_that.principalRepayment,_that.serviceChargeRepayment,_that.installment,_that.principalAmount,_that.serviceCharge);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? date, @LenientDouble()  double? receipt, @LenientDouble()  double? payment,  String? loanNo,  String? disburseDate, @LenientDouble()  double? disbursePrinciple, @LenientDouble()  double? disburseServiceCharge, @LenientDouble()  double? principalRepayment, @LenientDouble()  double? serviceChargeRepayment, @LenientDouble()  double? installment, @LenientDouble()  double? principalAmount, @LenientDouble()  double? serviceCharge)?  $default,) {final _that = this;
switch (_that) {
case _ExportReportModel() when $default != null:
return $default(_that.date,_that.receipt,_that.payment,_that.loanNo,_that.disburseDate,_that.disbursePrinciple,_that.disburseServiceCharge,_that.principalRepayment,_that.serviceChargeRepayment,_that.installment,_that.principalAmount,_that.serviceCharge);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExportReportModel implements ExportReportModel {
  const _ExportReportModel({this.date, @LenientDouble() this.receipt, @LenientDouble() this.payment, this.loanNo, this.disburseDate, @LenientDouble() this.disbursePrinciple, @LenientDouble() this.disburseServiceCharge, @LenientDouble() this.principalRepayment, @LenientDouble() this.serviceChargeRepayment, @LenientDouble() this.installment, @LenientDouble() this.principalAmount, @LenientDouble() this.serviceCharge});
  factory _ExportReportModel.fromJson(Map<String, dynamic> json) => _$ExportReportModelFromJson(json);

@override final  String? date;
@override@LenientDouble() final  double? receipt;
@override@LenientDouble() final  double? payment;
@override final  String? loanNo;
@override final  String? disburseDate;
@override@LenientDouble() final  double? disbursePrinciple;
@override@LenientDouble() final  double? disburseServiceCharge;
@override@LenientDouble() final  double? principalRepayment;
@override@LenientDouble() final  double? serviceChargeRepayment;
@override@LenientDouble() final  double? installment;
@override@LenientDouble() final  double? principalAmount;
@override@LenientDouble() final  double? serviceCharge;

/// Create a copy of ExportReportModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExportReportModelCopyWith<_ExportReportModel> get copyWith => __$ExportReportModelCopyWithImpl<_ExportReportModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExportReportModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExportReportModel&&(identical(other.date, date) || other.date == date)&&(identical(other.receipt, receipt) || other.receipt == receipt)&&(identical(other.payment, payment) || other.payment == payment)&&(identical(other.loanNo, loanNo) || other.loanNo == loanNo)&&(identical(other.disburseDate, disburseDate) || other.disburseDate == disburseDate)&&(identical(other.disbursePrinciple, disbursePrinciple) || other.disbursePrinciple == disbursePrinciple)&&(identical(other.disburseServiceCharge, disburseServiceCharge) || other.disburseServiceCharge == disburseServiceCharge)&&(identical(other.principalRepayment, principalRepayment) || other.principalRepayment == principalRepayment)&&(identical(other.serviceChargeRepayment, serviceChargeRepayment) || other.serviceChargeRepayment == serviceChargeRepayment)&&(identical(other.installment, installment) || other.installment == installment)&&(identical(other.principalAmount, principalAmount) || other.principalAmount == principalAmount)&&(identical(other.serviceCharge, serviceCharge) || other.serviceCharge == serviceCharge));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,date,receipt,payment,loanNo,disburseDate,disbursePrinciple,disburseServiceCharge,principalRepayment,serviceChargeRepayment,installment,principalAmount,serviceCharge);

@override
String toString() {
  return 'ExportReportModel(date: $date, receipt: $receipt, payment: $payment, loanNo: $loanNo, disburseDate: $disburseDate, disbursePrinciple: $disbursePrinciple, disburseServiceCharge: $disburseServiceCharge, principalRepayment: $principalRepayment, serviceChargeRepayment: $serviceChargeRepayment, installment: $installment, principalAmount: $principalAmount, serviceCharge: $serviceCharge)';
}


}

/// @nodoc
abstract mixin class _$ExportReportModelCopyWith<$Res> implements $ExportReportModelCopyWith<$Res> {
  factory _$ExportReportModelCopyWith(_ExportReportModel value, $Res Function(_ExportReportModel) _then) = __$ExportReportModelCopyWithImpl;
@override @useResult
$Res call({
 String? date,@LenientDouble() double? receipt,@LenientDouble() double? payment, String? loanNo, String? disburseDate,@LenientDouble() double? disbursePrinciple,@LenientDouble() double? disburseServiceCharge,@LenientDouble() double? principalRepayment,@LenientDouble() double? serviceChargeRepayment,@LenientDouble() double? installment,@LenientDouble() double? principalAmount,@LenientDouble() double? serviceCharge
});




}
/// @nodoc
class __$ExportReportModelCopyWithImpl<$Res>
    implements _$ExportReportModelCopyWith<$Res> {
  __$ExportReportModelCopyWithImpl(this._self, this._then);

  final _ExportReportModel _self;
  final $Res Function(_ExportReportModel) _then;

/// Create a copy of ExportReportModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = freezed,Object? receipt = freezed,Object? payment = freezed,Object? loanNo = freezed,Object? disburseDate = freezed,Object? disbursePrinciple = freezed,Object? disburseServiceCharge = freezed,Object? principalRepayment = freezed,Object? serviceChargeRepayment = freezed,Object? installment = freezed,Object? principalAmount = freezed,Object? serviceCharge = freezed,}) {
  return _then(_ExportReportModel(
date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String?,receipt: freezed == receipt ? _self.receipt : receipt // ignore: cast_nullable_to_non_nullable
as double?,payment: freezed == payment ? _self.payment : payment // ignore: cast_nullable_to_non_nullable
as double?,loanNo: freezed == loanNo ? _self.loanNo : loanNo // ignore: cast_nullable_to_non_nullable
as String?,disburseDate: freezed == disburseDate ? _self.disburseDate : disburseDate // ignore: cast_nullable_to_non_nullable
as String?,disbursePrinciple: freezed == disbursePrinciple ? _self.disbursePrinciple : disbursePrinciple // ignore: cast_nullable_to_non_nullable
as double?,disburseServiceCharge: freezed == disburseServiceCharge ? _self.disburseServiceCharge : disburseServiceCharge // ignore: cast_nullable_to_non_nullable
as double?,principalRepayment: freezed == principalRepayment ? _self.principalRepayment : principalRepayment // ignore: cast_nullable_to_non_nullable
as double?,serviceChargeRepayment: freezed == serviceChargeRepayment ? _self.serviceChargeRepayment : serviceChargeRepayment // ignore: cast_nullable_to_non_nullable
as double?,installment: freezed == installment ? _self.installment : installment // ignore: cast_nullable_to_non_nullable
as double?,principalAmount: freezed == principalAmount ? _self.principalAmount : principalAmount // ignore: cast_nullable_to_non_nullable
as double?,serviceCharge: freezed == serviceCharge ? _self.serviceCharge : serviceCharge // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
