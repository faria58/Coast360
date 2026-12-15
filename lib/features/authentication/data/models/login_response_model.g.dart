// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LoginResponseModel _$LoginResponseModelFromJson(Map<String, dynamic> json) =>
    _LoginResponseModel(
      refreshToken: json['refreshToken'] as String? ?? '',
      authToken: json['authToken'] as String? ?? '',
      modules:
          (json['modules'] as List<dynamic>?)
              ?.map((e) => ModuleModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ModuleModel>[],
      personal: json['personal'] == null
          ? null
          : PersonalModel.fromJson(json['personal'] as Map<String, dynamic>),
      isPrivilegedUser: json['isPrivilegedUser'] as bool? ?? false,
    );

Map<String, dynamic> _$LoginResponseModelToJson(_LoginResponseModel instance) =>
    <String, dynamic>{
      'refreshToken': instance.refreshToken,
      'authToken': instance.authToken,
      'modules': instance.modules,
      'personal': instance.personal,
      'isPrivilegedUser': instance.isPrivilegedUser,
    };

_ModuleModel _$ModuleModelFromJson(Map<String, dynamic> json) => _ModuleModel(
  moduleId: const LenientInt().fromJson(json['module_id']),
  roleIds: json['role_id'] == null
      ? const <int>[]
      : const RoleIds().fromJson(json['role_id']),
  roleShortCode: json['role_short_code'] as String?,
  moduleName: json['module_name'] as String?,
  title: json['title'] as String?,
  url: json['url'] as String?,
  iconClass: json['icon_class'] as String?,
  colorClass: json['secend_div_class'] as String?,
  displayOrder: const LenientInt().fromJson(json['display_order']),
);

Map<String, dynamic> _$ModuleModelToJson(_ModuleModel instance) =>
    <String, dynamic>{
      'module_id': const LenientInt().toJson(instance.moduleId),
      'role_id': const RoleIds().toJson(instance.roleIds),
      'role_short_code': instance.roleShortCode,
      'module_name': instance.moduleName,
      'title': instance.title,
      'url': instance.url,
      'icon_class': instance.iconClass,
      'secend_div_class': instance.colorClass,
      'display_order': const LenientInt().toJson(instance.displayOrder),
    };

_PersonalModel _$PersonalModelFromJson(Map<String, dynamic> json) =>
    _PersonalModel(
      userId: const LenientInt().fromJson(json['userId']),
      employeeId: const LenientInt().fromJson(json['employeeId']),
      empCode: json['emp_code'] as String?,
      empName: json['emp_name'] as String?,
      officeId: const LenientInt().fromJson(json['office_id']),
      officeName: json['office_name'] as String?,
      officeTypeId: const LenientInt().fromJson(json['office_type_id']),
      officeType: json['office_type'] as String?,
      email: json['email'] as String?,
      department: json['department'] as String?,
      designation: json['designation'] as String?,
      imageUrl: json['image_url'] as String?,
    );

Map<String, dynamic> _$PersonalModelToJson(_PersonalModel instance) =>
    <String, dynamic>{
      'userId': const LenientInt().toJson(instance.userId),
      'employeeId': const LenientInt().toJson(instance.employeeId),
      'emp_code': instance.empCode,
      'emp_name': instance.empName,
      'office_id': const LenientInt().toJson(instance.officeId),
      'office_name': instance.officeName,
      'office_type_id': const LenientInt().toJson(instance.officeTypeId),
      'office_type': instance.officeType,
      'email': instance.email,
      'department': instance.department,
      'designation': instance.designation,
      'image_url': instance.imageUrl,
    };
