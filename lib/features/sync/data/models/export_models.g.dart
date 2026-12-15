// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ExportModel _$ExportModelFromJson(Map<String, dynamic> json) => _ExportModel(
  transactionDate: json['transactionDate'] as String?,
  registers: (json['registers'] as List<dynamic>?)
      ?.map((e) => RegisterModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  components: (json['components'] as List<dynamic>?)
      ?.map((e) => ComponentModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  purposes: (json['purposes'] as List<dynamic>?)
      ?.map((e) => PurposeModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  groups: (json['groups'] as List<dynamic>?)
      ?.map((e) => GroupModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  members: (json['members'] as List<dynamic>?)
      ?.map((e) => ExportMemberModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  geolocations: (json['geolocations'] as List<dynamic>?)
      ?.map((e) => GeoLocationModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  occupation: (json['occupation'] as List<dynamic>?)
      ?.map((e) => e as Map<String, dynamic>)
      .toList(),
  maritalStatus: (json['maritalStatus'] as List<dynamic>?)
      ?.map((e) => e as Map<String, dynamic>)
      .toList(),
  gender: (json['gender'] as List<dynamic>?)
      ?.map((e) => e as Map<String, dynamic>)
      .toList(),
  academicQualification: (json['academicQualification'] as List<dynamic>?)
      ?.map((e) => e as Map<String, dynamic>)
      .toList(),
  remarks: (json['remarks'] as List<dynamic>?)
      ?.map((e) => e as Map<String, dynamic>)
      .toList(),
);

Map<String, dynamic> _$ExportModelToJson(_ExportModel instance) =>
    <String, dynamic>{
      'transactionDate': instance.transactionDate,
      'registers': instance.registers,
      'components': instance.components,
      'purposes': instance.purposes,
      'groups': instance.groups,
      'members': instance.members,
      'geolocations': instance.geolocations,
      'occupation': instance.occupation,
      'maritalStatus': instance.maritalStatus,
      'gender': instance.gender,
      'academicQualification': instance.academicQualification,
      'remarks': instance.remarks,
    };

_GeoLocationModel _$GeoLocationModelFromJson(Map<String, dynamic> json) =>
    _GeoLocationModel(
      geoLocationId: (json['geoLocationId'] as num).toInt(),
      geoLocationType: (json['geoLocationType'] as num?)?.toInt() ?? 0,
      geoLocationCode: json['geoLocationCode'] as String? ?? '',
      geoLocationName: json['geoLocationName'] as String? ?? '',
      parentId: (json['parentId'] as num?)?.toInt(),
      isActive: json['isActive'] as bool? ?? true,
    );

Map<String, dynamic> _$GeoLocationModelToJson(_GeoLocationModel instance) =>
    <String, dynamic>{
      'geoLocationId': instance.geoLocationId,
      'geoLocationType': instance.geoLocationType,
      'geoLocationCode': instance.geoLocationCode,
      'geoLocationName': instance.geoLocationName,
      'parentId': instance.parentId,
      'isActive': instance.isActive,
    };

_RegisterModel _$RegisterModelFromJson(Map<String, dynamic> json) =>
    _RegisterModel(
      registerId: (json['registerId'] as num).toInt(),
      registerName: json['registerName'] as String? ?? '',
    );

Map<String, dynamic> _$RegisterModelToJson(_RegisterModel instance) =>
    <String, dynamic>{
      'registerId': instance.registerId,
      'registerName': instance.registerName,
    };

_ComponentModel _$ComponentModelFromJson(Map<String, dynamic> json) =>
    _ComponentModel(
      componentId: (json['componentId'] as num).toInt(),
      componentName: json['componentName'] as String? ?? '',
      paymentFrequency: json['paymentFrequency'] as String?,
      minimumLimit: const LenientDouble().fromJson(json['minimumLimit']),
      maximumLimit: const LenientDouble().fromJson(json['maximumLimit']),
      loanType: json['loanType'] as String?,
    );

Map<String, dynamic> _$ComponentModelToJson(_ComponentModel instance) =>
    <String, dynamic>{
      'componentId': instance.componentId,
      'componentName': instance.componentName,
      'paymentFrequency': instance.paymentFrequency,
      'minimumLimit': const LenientDouble().toJson(instance.minimumLimit),
      'maximumLimit': const LenientDouble().toJson(instance.maximumLimit),
      'loanType': instance.loanType,
    };

_PurposeModel _$PurposeModelFromJson(Map<String, dynamic> json) =>
    _PurposeModel(
      purposeId: (json['purposeId'] as num).toInt(),
      purposeName: json['purposeName'] as String? ?? '',
    );

Map<String, dynamic> _$PurposeModelToJson(_PurposeModel instance) =>
    <String, dynamic>{
      'purposeId': instance.purposeId,
      'purposeName': instance.purposeName,
    };

_GroupModel _$GroupModelFromJson(Map<String, dynamic> json) => _GroupModel(
  groupId: const LenientRequiredInt().fromJson(json['groupId']),
  groupName: json['groupName'] as String? ?? '',
  latitude: const LenientDouble().fromJson(json['latitude']),
  longitude: const LenientDouble().fromJson(json['longitude']),
);

Map<String, dynamic> _$GroupModelToJson(_GroupModel instance) =>
    <String, dynamic>{
      'groupId': const LenientRequiredInt().toJson(instance.groupId),
      'groupName': instance.groupName,
      'latitude': const LenientDouble().toJson(instance.latitude),
      'longitude': const LenientDouble().toJson(instance.longitude),
    };

_ExportMemberModel _$ExportMemberModelFromJson(Map<String, dynamic> json) =>
    _ExportMemberModel(
      memberId: (json['memberId'] as num).toInt(),
      groupId: (json['groupId'] as num).toInt(),
      memberCode: json['memberCode'] as String? ?? '',
      memberName: json['memberName'] as String? ?? '',
      contactNoOwn: json['contactNoOwn'] as String?,
      presentAddress: json['presentAddress'] as String?,
      latitude: const LenientDouble().fromJson(json['latitude']),
      longitude: const LenientDouble().fromJson(json['longitude']),
      showingComponentId: (json['showingComponentId'] as num?)?.toInt(),
      generalSaving: readGeneralSaving(json, 'generalSaving') == null
          ? null
          : GeneralSavingModel.fromJson(
              readGeneralSaving(json, 'generalSaving') as Map<String, dynamic>,
            ),
      loans:
          (json['loans'] as List<dynamic>?)
              ?.map((e) => ExportLoanModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ExportLoanModel>[],
      termSavings:
          (json['termSavings'] as List<dynamic>?)
              ?.map((e) => e as Map<String, dynamic>)
              .toList() ??
          const <Map<String, dynamic>>[],
      reports:
          (json['reports'] as List<dynamic>?)
              ?.map(
                (e) => ExportReportModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <ExportReportModel>[],
    );

Map<String, dynamic> _$ExportMemberModelToJson(_ExportMemberModel instance) =>
    <String, dynamic>{
      'memberId': instance.memberId,
      'groupId': instance.groupId,
      'memberCode': instance.memberCode,
      'memberName': instance.memberName,
      'contactNoOwn': instance.contactNoOwn,
      'presentAddress': instance.presentAddress,
      'latitude': const LenientDouble().toJson(instance.latitude),
      'longitude': const LenientDouble().toJson(instance.longitude),
      'showingComponentId': instance.showingComponentId,
      'generalSaving': instance.generalSaving,
      'loans': instance.loans,
      'termSavings': instance.termSavings,
      'reports': instance.reports,
    };

_GeneralSavingModel _$GeneralSavingModelFromJson(Map<String, dynamic> json) =>
    _GeneralSavingModel(
      compulsorySummaryId: (json['compulsorySummaryId'] as num?)?.toInt(),
      compulsoryAmount: const LenientDouble().fromJson(
        json['compulsoryAmount'],
      ),
      voluntarySummaryId: (json['voluntarySummaryId'] as num?)?.toInt(),
      voluntaryAmount: const LenientDouble().fromJson(json['voluntaryAmount']),
    );

Map<String, dynamic> _$GeneralSavingModelToJson(
  _GeneralSavingModel instance,
) => <String, dynamic>{
  'compulsorySummaryId': instance.compulsorySummaryId,
  'compulsoryAmount': const LenientDouble().toJson(instance.compulsoryAmount),
  'voluntarySummaryId': instance.voluntarySummaryId,
  'voluntaryAmount': const LenientDouble().toJson(instance.voluntaryAmount),
};

_ExportLoanModel _$ExportLoanModelFromJson(Map<String, dynamic> json) =>
    _ExportLoanModel(
      summaryId: (json['summaryId'] as num).toInt(),
      loanComponentId: (json['loanComponentId'] as num).toInt(),
      component: json['component'] as String? ?? '',
      due: json['due'] == null
          ? 0
          : const LenientRequiredDouble().fromJson(json['due']),
      target: const LenientDouble().fromJson(readEitherCase(json, 'target')),
      realizableAmount: const LenientDouble().fromJson(
        readEitherCase(json, 'realizableAmount'),
      ),
    );

Map<String, dynamic> _$ExportLoanModelToJson(
  _ExportLoanModel instance,
) => <String, dynamic>{
  'summaryId': instance.summaryId,
  'loanComponentId': instance.loanComponentId,
  'component': instance.component,
  'due': const LenientRequiredDouble().toJson(instance.due),
  'target': const LenientDouble().toJson(instance.target),
  'realizableAmount': const LenientDouble().toJson(instance.realizableAmount),
};

_ExportReportModel _$ExportReportModelFromJson(Map<String, dynamic> json) =>
    _ExportReportModel(
      date: json['date'] as String?,
      receipt: const LenientDouble().fromJson(json['receipt']),
      payment: const LenientDouble().fromJson(json['payment']),
      loanNo: json['loanNo'] as String?,
      disburseDate: json['disburseDate'] as String?,
      disbursePrinciple: const LenientDouble().fromJson(
        json['disbursePrinciple'],
      ),
      disburseServiceCharge: const LenientDouble().fromJson(
        json['disburseServiceCharge'],
      ),
      principalRepayment: const LenientDouble().fromJson(
        json['principalRepayment'],
      ),
      serviceChargeRepayment: const LenientDouble().fromJson(
        json['serviceChargeRepayment'],
      ),
      installment: const LenientDouble().fromJson(json['installment']),
      principalAmount: const LenientDouble().fromJson(json['principalAmount']),
      serviceCharge: const LenientDouble().fromJson(json['serviceCharge']),
    );

Map<String, dynamic> _$ExportReportModelToJson(
  _ExportReportModel instance,
) => <String, dynamic>{
  'date': instance.date,
  'receipt': const LenientDouble().toJson(instance.receipt),
  'payment': const LenientDouble().toJson(instance.payment),
  'loanNo': instance.loanNo,
  'disburseDate': instance.disburseDate,
  'disbursePrinciple': const LenientDouble().toJson(instance.disbursePrinciple),
  'disburseServiceCharge': const LenientDouble().toJson(
    instance.disburseServiceCharge,
  ),
  'principalRepayment': const LenientDouble().toJson(
    instance.principalRepayment,
  ),
  'serviceChargeRepayment': const LenientDouble().toJson(
    instance.serviceChargeRepayment,
  ),
  'installment': const LenientDouble().toJson(instance.installment),
  'principalAmount': const LenientDouble().toJson(instance.principalAmount),
  'serviceCharge': const LenientDouble().toJson(instance.serviceCharge),
};
