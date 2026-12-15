import 'package:equatable/equatable.dart';

import '../../../../core/utils/app_date.dart';
import 'member_form.dart';
import 'member_vocabularies.dart';

/// The member-creation payload, named field-for-field against the
/// `/api/v1/member` contract.
///
/// This is the same set of keys the form used to assemble as a
/// `Map<String, dynamic>`, in the same order, with the same values. What
/// changed is that the contract is now a class: a mistyped key is a compile
/// error, and the wire shape is confined to [toJson] rather than being spread
/// through a widget.
///
/// Two things are deliberately still null, and are not oversights:
///
/// * **The lookup-driven ids are null until their endpoints exist.** Occupation,
///   academic qualification and the reference member all have a selection on the
///   form, so they are sent when chosen; the *categories* themselves are real
///   server lists, so they are sent when the server offers them.
/// * **`isRenter` is hardcoded false.** The form collects no renter control —
///   there is no checkbox behind this field — so it reports false. If the server
///   requires a real answer, the field needs a control and a value, not a
///   different default.
///
/// Fields the form collects but the payload has no slot for are named in
/// [MemberFormValues] and documented there.
class MemberEntryPayload extends Equatable {
  const MemberEntryPayload({
    this.officeId,
    this.groupId,
    this.transactionDate,
    this.admissionDate,
    required this.authorizedEmployeeId,
    required this.memberName,
    required this.maritalStatus,
    required this.gender,
    this.age,
    required this.previouslyLoanReceiver,
    required this.relatedToOtherProgram,
    required this.memberOfOtherOrganization,
    required this.sameAsPresent,
    this.occupationId,
    this.fatherName,
    this.motherName,
    this.spouseName,
    this.dateOfBirth,
    this.nationalId,
    this.smartCard,
    this.birthCertificate,
    this.tin,
    this.contactNoOwn,
    this.mobileNumber,
    this.academicQualificationId,
    this.memberRemarks,
    this.memberImg,
    this.signatureImg,
    this.nidFrontImg,
    this.nidBackImg,
    this.admissionFee,
    this.passbookFee,
    this.passbookNo,
    this.verificationNote,
    this.securitySavingTarget,
    this.volunteerSavingTarget,
    this.presentAddress,
    this.permanentAddress,
    this.referenceMemberId,
    this.identifierName,
    this.relationWithIdentifier,
    this.totalFamilyMember,
    this.totalChildren,
    this.totalIncome,
    this.incomeType,
    this.incomeAmt,
    this.initialSavingAmountCompulsury,
    this.residentialHouseArea,
    this.arableLandArea,
    this.presentIds = const {},
    this.permanentIds = const {},
    this.isRenter = false,
    this.groupName,
    this.authorizedEmployeeName,
    this.referenceMemberName,
    this.occupationLabel,
    this.academicQualification,
    this.maritalStatusLabel,
    this.genderLabel,
    this.presentCountryName,
    this.presentDivisionName,
    this.presentDistrictName,
    this.presentUpazilaName,
    this.presentUnionName,
    this.presentVillageName,
    this.permanentCountryName,
    this.permanentDivisionName,
    this.permanentDistrictName,
    this.permanentUpazilaName,
    this.permanentUnionName,
    this.permanentVillageName,
  });

  final int? officeId;
  final int? groupId;

  /// The transaction date is the lockable "today" of the system, and the
  /// admission date is prefilled from it. Both are set together, and both are
  /// null only before the working date has been read — in which case the
  /// validation has not run and no submit can reach here.
  final DateTime? transactionDate;
  final DateTime? admissionDate;

  final int authorizedEmployeeId;
  final String memberName;
  final String maritalStatus;
  final String gender;
  final int? age;

  final int? occupationId;
  final String? fatherName;
  final String? motherName;
  final String? spouseName;
  final DateTime? dateOfBirth;
  final String? nationalId;
  final String? smartCard;
  final String? birthCertificate;
  final String? tin;
  final String? contactNoOwn;
  final String? mobileNumber;
  final int? academicQualificationId;
  final int? memberRemarks;

  final String? memberImg;
  final String? signatureImg;
  final String? nidFrontImg;
  final String? nidBackImg;

  final int? admissionFee;
  final int? passbookFee;
  final String? passbookNo;
  final String? verificationNote;
  final int? securitySavingTarget;
  final int? volunteerSavingTarget;

  /// Location ids by level. Absent levels are omitted from the payload, which
  /// is what lets the form stay bookable offline with no location data at all.
  final Map<MemberLocationLevel, int> presentIds;
  final Map<MemberLocationLevel, int> permanentIds;
  final String? presentAddress;
  final String? permanentAddress;

  /// No control exists for this on the form; see the class doc.
  final bool isRenter;

  /// The step-5 declaration tick boxes. Booleans ride the wire as the strings
  /// `true` / `false` rather than being omitted, so an explicit false is sent
  /// rather than leaving the server to assume one.
  final bool previouslyLoanReceiver;
  final bool relatedToOtherProgram;
  final bool memberOfOtherOrganization;

  /// Carried for the record only. The permanent side is read from [permanentIds]
  /// via [MemberFormValues.permanentId], which already mirrors the present side
  /// when the officer ticked "same as present", so nothing here depends on it.
  final bool sameAsPresent;

  final int? referenceMemberId;
  final String? identifierName;
  final String? relationWithIdentifier;
  final int? totalFamilyMember;
  final int? totalChildren;
  final int? totalIncome;
  final String? incomeType;
  final int? incomeAmt;
  final int? initialSavingAmountCompulsury;
  final String? residentialHouseArea;
  final String? arableLandArea;

  final String? groupName;
  final String? authorizedEmployeeName;
  final String? referenceMemberName;
  final String? occupationLabel;
  final String? academicQualification;
  final String? maritalStatusLabel;
  final String? genderLabel;
  final String? presentCountryName;
  final String? presentDivisionName;
  final String? presentDistrictName;
  final String? presentUpazilaName;
  final String? presentUnionName;
  final String? presentVillageName;
  final String? permanentCountryName;
  final String? permanentDivisionName;
  final String? permanentDistrictName;
  final String? permanentUpazilaName;
  final String? permanentUnionName;
  final String? permanentVillageName;

  /// Reads what the officer entered off the form.
  ///
  /// [fallbackEmployeeId] is the logged-in officer's own id, used when no
  /// authorized person was picked — the officer is the authorized person unless
  /// a different one is chosen.
  ///
  /// The form's own requirements are checked before this runs, so the fields
  /// that the server requires are present. They are read defensively anyway: a
  /// crash here would be an officer standing in a field with a filled-in form
  /// and no way to save it, which is the one outcome this app exists to avoid.
  factory MemberEntryPayload.fromForm(
    MemberFormValues form, {
    required int? fallbackEmployeeId,
    int? fallbackOfficeId,
    DateTime? serverTransactionDate,
  }) {
    final admitted = serverTransactionDate ?? form.admissionDate;
    final presentCountryOption =
        form.locationAt(MemberAddressSide.present, MemberLocationLevel.country);
    final presentDivisionOption =
        form.locationAt(MemberAddressSide.present, MemberLocationLevel.division);
    final presentDistrictOption =
        form.locationAt(MemberAddressSide.present, MemberLocationLevel.district);
    final presentUpazilaOption =
        form.locationAt(MemberAddressSide.present, MemberLocationLevel.upazila);
    final presentUnionOption =
        form.locationAt(MemberAddressSide.present, MemberLocationLevel.union);
    final presentVillageOption =
        form.locationAt(MemberAddressSide.present, MemberLocationLevel.village);

    final permanentCountryOption = form.sameAsPresent
        ? presentCountryOption
        : form.locationAt(
            MemberAddressSide.permanent, MemberLocationLevel.country);
    final permanentDivisionOption = form.sameAsPresent
        ? presentDivisionOption
        : form.locationAt(
            MemberAddressSide.permanent, MemberLocationLevel.division);
    final permanentDistrictOption = form.sameAsPresent
        ? presentDistrictOption
        : form.locationAt(
            MemberAddressSide.permanent, MemberLocationLevel.district);
    final permanentUpazilaOption = form.sameAsPresent
        ? presentUpazilaOption
        : form.locationAt(
            MemberAddressSide.permanent, MemberLocationLevel.upazila);
    final permanentUnionOption = form.sameAsPresent
        ? presentUnionOption
        : form.locationAt(
            MemberAddressSide.permanent, MemberLocationLevel.union);
    final permanentVillageOption = form.sameAsPresent
        ? presentVillageOption
        : form.locationAt(
            MemberAddressSide.permanent, MemberLocationLevel.village);

    return MemberEntryPayload(
      officeId: fallbackOfficeId,
      groupId: form.group?.id,
      transactionDate: admitted,
      admissionDate: admitted,
      authorizedEmployeeId:
          form.authorizedPerson?.value ?? fallbackEmployeeId ?? 0,
      memberName: form.memberName ?? '',
      occupationId: form.occupation?.value,
      fatherName: form.fatherName,
      motherName: form.motherName,
      spouseName: form.spouseName,
      maritalStatus: form.maritalStatus?.wireCode ?? '',
      gender: form.gender?.wireCode ?? '',
      dateOfBirth: form.dateOfBirth,
      // Measured against the transaction date, so backdating the working date
      // moves the age with it rather than measuring against the device clock.
      age: admitted == null ? null : form.ageInYears(admitted),
      nationalId: form.nationalId,
      smartCard: form.smartCard,
      birthCertificate: form.birthCertificateNo,
      tin: form.tin,
      contactNoOwn: form.contactNo,
      mobileNumber: form.mobileNumber,
      academicQualificationId: form.academicQualification?.value,
      memberRemarks: form.remarksOption?.value != null &&
              form.remarksOption!.value != 0
          ? form.remarksOption!.value
          : int.tryParse(form.remarks ?? ''),
      memberImg: form.files[MemberFileField.memberImg],
      signatureImg: form.files[MemberFileField.signatureImg],
      nidFrontImg: form.files[MemberFileField.nidFrontImg],
      nidBackImg: form.files[MemberFileField.nidBackImg],
      admissionFee: form.admissionFee,
      passbookFee: form.passbookFee,
      passbookNo: form.passbookNo,
      verificationNote: form.verificationNote,
      securitySavingTarget: form.securitySavingTarget,
      volunteerSavingTarget: form.volunteerSavingTarget,
      presentIds: _ids(form, MemberAddressSide.present),
      permanentIds: _ids(form, MemberAddressSide.permanent),
      presentAddress: form.addressLine(MemberAddressSide.present),
      permanentAddress: form.permanentAddressLine,
      isRenter: form.isRenter,
      referenceMemberId: form.referenceMember?.value,
      identifierName: form.identifierName,
      relationWithIdentifier: form.relationWith,
      totalFamilyMember: form.totalFamilyMember,
      totalChildren: form.totalChildren,
      totalIncome: form.totalIncome,
      incomeType: form.incomeType,
      incomeAmt: form.incomeAmount,
      initialSavingAmountCompulsury: form.initialSavingAmount,
      residentialHouseArea: form.residentialHouseArea,
      arableLandArea: form.arableLandArea,
      previouslyLoanReceiver: form.previouslyLoanReceiver,
      relatedToOtherProgram: form.relatedToOtherProgram,
      memberOfOtherOrganization: form.memberOfOtherOrganization,
      sameAsPresent: form.sameAsPresent,
      groupName: form.group?.name,
      authorizedEmployeeName: form.authorizedPerson?.text,
      referenceMemberName: form.referenceMember?.text,
      occupationLabel: form.occupation?.text,
      academicQualification: form.academicQualification?.text,
      maritalStatusLabel: form.maritalStatus?.text,
      genderLabel: form.gender?.text,
      presentCountryName: presentCountryOption?.text,
      presentDivisionName: presentDivisionOption?.text,
      presentDistrictName: presentDistrictOption?.text,
      presentUpazilaName: presentUpazilaOption?.text,
      presentUnionName: presentUnionOption?.text,
      presentVillageName: presentVillageOption?.text,
      permanentCountryName: permanentCountryOption?.text,
      permanentDivisionName: permanentDivisionOption?.text,
      permanentDistrictName: permanentDistrictOption?.text,
      permanentUpazilaName: permanentUpazilaOption?.text,
      permanentUnionName: permanentUnionOption?.text,
      permanentVillageName: permanentVillageOption?.text,
    );
  }

  /// The chosen ids for one address side, honouring "same as present" by
  /// reading the present side when the permanent one is a mirror.
  static Map<MemberLocationLevel, int> _ids(
    MemberFormValues form,
    MemberAddressSide side,
  ) {
    final ids = <MemberLocationLevel, int>{};
    for (final level in MemberLocationLevel.values) {
      final id = side.isPermanent
          ? form.permanentId(level)
          : form.presentId(level);
      if (id != null) ids[level] = id;
    }
    return ids;
  }

  /// The wire shape, in the contract's own order.
  ///
  /// Nulls are included deliberately: the data source drops them when it builds
  /// the multipart body, and keeping them here means this map matches the
  /// contract document field-for-field rather than quietly omitting the fields
  /// that are currently always null.
  Map<String, dynamic> toJson() => {
        'officeId': officeId,
        'groupId': groupId,
        'admissionDate': _date(admissionDate ?? transactionDate),
        'memberName': memberName,
        'occupationId': occupationId,
        'fatherName': fatherName,
        'motherName': motherName,
        'maritalStatus': maritalStatus,
        'spouseName': spouseName,
        'gender': gender,
        'dateOfBirth': _isoDate(dateOfBirth),
        'BirthYear': dateOfBirth?.year.toString(),
        'age': age,
        'nationalId': nationalId,
        'smartCard': smartCard,
        'birthCertificate': birthCertificate,
        'birthCertificateVerified': null,
        'tin': tin,
        'otherIdType': null,
        'otherIdNumber': null,
        'contactNoOwn': contactNoOwn,
        'mobileNumber': mobileNumber,
        'academicQualificationId': academicQualificationId,
        'memberRemarks': memberRemarks,
        'noOfDependents': null,
        'memberImg': memberImg,
        'memberImgPreview': null,
        'signatureImg': signatureImg,
        'signatureImgPreview': null,
        'nidFrontImg': nidFrontImg,
        'nidFrontImgPreview': null,
        'nidBackImg': nidBackImg,
        'nidBackImgPreview': null,
        'authorizedEmployeeId': authorizedEmployeeId,
        'ovalDate': null,
        'maximumMember': null,
        'currentMember': null,
        'admissionFee': admissionFee,
        'passbookFee': passbookFee,
        'applicationNo': null,
        'passbookNo': passbookNo,
        'verificationNote': verificationNote,
        'securitySavingTarget': securitySavingTarget,
        'volunteerSavingTarget': volunteerSavingTarget,
        'presentCountryId': presentIds[MemberLocationLevel.country],
        'presentDivisionId': presentIds[MemberLocationLevel.division],
        'presentDistrictId': presentIds[MemberLocationLevel.district],
        'presentUpazilaId': presentIds[MemberLocationLevel.upazila],
        'presentUnionId': presentIds[MemberLocationLevel.union],
        'presentVillageId': presentIds[MemberLocationLevel.village],
        'presentAddress': presentAddress,
        'permanentCountryId': permanentIds[MemberLocationLevel.country],
        'permanentDivisionId': permanentIds[MemberLocationLevel.division],
        'permanentDistrictId': permanentIds[MemberLocationLevel.district],
        'permanentUpazilaId': permanentIds[MemberLocationLevel.upazila],
        'permanentUnionId': permanentIds[MemberLocationLevel.union],
        'permanentVillageId': permanentIds[MemberLocationLevel.village],
        'permanentAddress': permanentAddress,
        'isRenter': isRenter,
        'referenceMemberId': referenceMemberId,
        'identifierName': identifierName,
        'relationWithIdentifier': relationWithIdentifier,
        'totalFamilyMember': totalFamilyMember,
        'totalChildren': totalChildren,
        'totalIncome': totalIncome,
        'incomeType': incomeType,
        'incomeAmt': incomeAmt,
        'initialSavingAmountCompulsury': initialSavingAmountCompulsury,
        'residentialHouseArea': residentialHouseArea,
        'arableLandArea': arableLandArea,
        'latitude': null,
        'longitude': null,
        'memberOfOtherOrganization': memberOfOtherOrganization,
        'previouslyLoanReceiver': previouslyLoanReceiver,
        'relatedOtherProgram': relatedToOtherProgram,
        'groupName': groupName,
        'authorizedEmployeeName': authorizedEmployeeName,
        'referenceMemberName': referenceMemberName,
        'occupationLabel': occupationLabel,
        'academicQualification': academicQualification,
        'maritalStatusLabel': maritalStatusLabel,
        'genderLabel': genderLabel,
        'presentCountryName': presentCountryName,
        'presentDivisionName': presentDivisionName,
        'presentDistrictName': presentDistrictName,
        'presentUpazilaName': presentUpazilaName,
        'presentUnionName': presentUnionName,
        'presentVillageName': presentVillageName,
        'permanentCountryName': permanentCountryName,
        'permanentDivisionName': permanentDivisionName,
        'permanentDistrictName': permanentDistrictName,
        'permanentUpazilaName': permanentUpazilaName,
        'permanentUnionName': permanentUnionName,
        'permanentVillageName': permanentVillageName,
      };

  /// `yyyy-MM-dd`, the shape the member API dateOfBirth field sends.
  static String? _isoDate(DateTime? date) => date == null
      ? null
      : '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  /// `yyyy-MM-dd`, the shape the member API admissionDate field sends.
  static String? _date(DateTime? date) =>
      date == null ? null : AppDate.member(date);

  @override
  List<Object?> get props => [
        officeId,
        groupId,
        transactionDate,
        memberName,
        nationalId,
        contactNoOwn,
        age,
        presentIds,
        permanentIds,
      ];
}
