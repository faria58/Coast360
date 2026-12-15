import 'package:equatable/equatable.dart';

import 'dart:io';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/app_date.dart';
import '../../data/models/member_dropdowns.dart';
import 'member_vocabularies.dart';

/// Everything the officer has entered, as one immutable value.
///
/// This replaces eight parallel `Map<String, …>` keyed by field name that the
/// form used to carry in its `State`. The maps had no compile-time link to the
/// fields that read them — a typo in a key was a silently missing value, and
/// `location` was a textbook example: the form wrote into it and nothing ever
/// read it back.
///
/// Fields are named rather than keyed, so a wrong name is a compile error, and
/// every value the payload needs is a getter away.
class MemberFormValues extends Equatable {
  const MemberFormValues({
    this.group,
    this.text = const {},
    this.maritalStatus,
    this.gender,
    this.dates = const {},
    this.lookups = const {},
    this.locations = const {},
    this.files = const {},
    this.sameAsPresent = false,
    this.isRenter = false,
    this.previouslyLoanReceiver = false,
    this.relatedToOtherProgram = false,
    this.memberOfOtherOrganization = false,
  });

  /// An empty form — the state the screen starts in before any entry.
  static const MemberFormValues empty = MemberFormValues();

  /// Rebuilds the form from a queued member payload — the inverse of
  /// `MemberEntryPayload.fromForm(...).toJson()`, so the Sync screen can open
  /// a member that is waiting to be sent.
  ///
  /// The payload keeps ids, not labels, so labels come from what is at hand:
  ///
  /// * **Lookups** (occupation, authorized person, …) are matched against
  ///   [lookups] when they loaded; otherwise the id is kept with a blank label,
  ///   which the screen shows as "kept — connect to change".
  /// * **Locations** need no server: the address line the payload sends is the
  ///   chosen level names in level order, followed by the free-text home
  ///   location, so it is split back apart.
  /// * **Photos** are local file paths; one the OS has since cleared is
  ///   dropped and reported in [QueuedMemberForm.missingPhotos].
  ///
  /// [groups] are the downloaded groups; a group no longer among them keeps its
  /// id so the payload is unchanged.
  static QueuedMemberForm fromPayload(
    Map<String, dynamic> json, {
    List<GroupRow> groups = const [],
    Map<String, List<MemberDropdownOption>> lookups = const {},
    bool Function(String path)? fileExists,
  }) {
    final exists = fileExists ?? (path) => File(path).existsSync();

    String? str(String key) {
      final value = json[key];
      if (value == null) return null;
      final text = value.toString().trim();
      return text.isEmpty ? null : text;
    }

    int? integer(String key) => switch (json[key]) {
      final num n => n.toInt(),
      final String s => int.tryParse(s.trim()),
      _ => null,
    };

    bool flag(String key) => switch (json[key]) {
      final bool b => b,
      final String s => s.toLowerCase() == 'true',
      _ => false,
    };

    final text = <MemberTextField, String>{
      for (final (field, key) in _textKeys)
        if (str(key) != null) field: str(key)!,
      for (final (field, key) in _numberKeys)
        if (integer(key) != null) field: '${integer(key)}',
    };

    final dates = <MemberDateField, DateTime>{
      MemberDateField.admissionDate: ?AppDate.tryParseMember(
        str('admissionDate'),
      ),
      MemberDateField.dateOfBirth: ?AppDate.tryParseMember(str('dateOfBirth')),
    };

    final lookupSelections = <MemberLookup, MemberDropdownOption>{};
    for (final (lookup, key) in _lookupKeys) {
      final id = integer(key);
      if (id == null || id == 0) continue;
      final known = (lookups[lookup.name] ?? const [])
          .where((o) => o.value == id)
          .firstOrNull;
      // The label the payload carried is the fallback when the lookup list did
      // not load: without it the round trip would rewrite a name as blank.
      final label = str(_lookupLabelKeys[lookup] ?? '');
      lookupSelections[lookup] =
          known ?? MemberDropdownOption(value: id, text: label ?? '');
    }

    // Locations, rebuilt per side from the ids and the address line.
    Map<MemberLocationLevel, int> idsFor(MemberAddressSide side) => {
      for (final level in MemberLocationLevel.values)
        level: ?_nonZero(integer(level.payloadIdKey(permanent: side.isPermanent))),
    };
    final presentIds = idsFor(MemberAddressSide.present);
    final permanentIds = idsFor(MemberAddressSide.permanent);

    // "Same as present" is not sent; it shows as both sides being identical.
    final sameAsPresent =
        presentIds.isNotEmpty &&
        _sameIds(presentIds, permanentIds) &&
        str('presentAddress') == str('permanentAddress');

    final locations = <MemberAddressSlot, MemberDropdownOption>{};
    void rebuild(MemberAddressSide side, Map<MemberLocationLevel, int> ids) {
      final parts = (str(side.isPermanent ? 'permanentAddress' : 'presentAddress') ?? '')
          .split(', ')
          .where((p) => p.isNotEmpty)
          .toList();
      final levels = [
        for (final level in MemberLocationLevel.values)
          if (ids.containsKey(level)) level,
      ];
      final named = parts.length >= levels.length;
      for (var i = 0; i < levels.length; i++) {
        locations[MemberAddressSlot(side, levels[i])] = MemberDropdownOption(
          value: ids[levels[i]]!,
          text: named ? parts[i] : '',
        );
      }
      if (named && parts.length > levels.length) {
        text[side.textField] = parts.sublist(levels.length).join(', ');
      }
    }

    rebuild(MemberAddressSide.present, presentIds);
    if (!sameAsPresent) rebuild(MemberAddressSide.permanent, permanentIds);

    final files = <MemberFileField, String>{};
    final missingPhotos = <MemberFileField>{};
    for (final field in MemberFileField.values) {
      final path = str(field.name);
      if (path == null) continue;
      if (exists(path)) {
        files[field] = path;
      } else {
        missingPhotos.add(field);
      }
    }

    final groupId = integer('groupId');
    final group = groupId == null
        ? null
        : groups.where((g) => g.id == groupId).firstOrNull ??
              GroupRow(id: groupId, registerId: 0, name: '');

    final values = MemberFormValues(
      group: group,
      text: text,
      maritalStatus: _codedOption(
        str('maritalStatus'),
        'maritalStatus',
        lookups,
        str('maritalStatusLabel'),
      ),
      gender: _codedOption(
        str('gender'),
        'gender',
        lookups,
        str('genderLabel'),
      ),
      dates: dates,
      lookups: lookupSelections,
      locations: locations,
      files: files,
      sameAsPresent: sameAsPresent,
      previouslyLoanReceiver: flag('previouslyLoanReceiver'),
      relatedToOtherProgram: flag('relatedOtherProgram'),
      memberOfOtherOrganization: flag('memberOfOtherOrganization'),
    );

    return QueuedMemberForm(
      values: values,
      missingPhotos: missingPhotos,
      labelsMissing:
          lookupSelections.values.any((o) => o.text.isEmpty) ||
          locations.values.any((o) => o.text.isEmpty),
    );
  }

  /// A marital-status or gender option for a wire code read back from the
  /// payload. Matched against the loaded list when it arrived so the officer
  /// sees the label; otherwise the code is kept on a label-less option, which
  /// the form still sends back unchanged.
  static MemberDropdownOption? _codedOption(
    String? code,
    String category,
    Map<String, List<MemberDropdownOption>> lookups,
    String? label,
  ) {
    if (code == null || code.isEmpty) return null;
    return (lookups[category] ?? const [])
            .where((o) => o.wireCode.toLowerCase() == code.toLowerCase())
            .firstOrNull ??
        MemberDropdownOption(value: 0, code: code, text: label ?? '');
  }

  /// The payload key carrying each lookup's display label, so a queued member
  /// reopened offline keeps the name it was queued with.
  static const _lookupLabelKeys = {
    MemberLookup.occupation: 'occupationLabel',
    MemberLookup.academicQualification: 'academicQualification',
    MemberLookup.authorizedPerson: 'authorizedEmployeeName',
    MemberLookup.referenceMember: 'referenceMemberName',
  };

  static int? _nonZero(int? id) => (id == null || id == 0) ? null : id;

  static bool _sameIds(
    Map<MemberLocationLevel, int> a,
    Map<MemberLocationLevel, int> b,
  ) => a.length == b.length && a.entries.every((e) => b[e.key] == e.value);

  /// Free-text fields and the payload key each is sent under.
  static const _textKeys = [
    (MemberTextField.memberName, 'memberName'),
    (MemberTextField.fatherName, 'fatherName'),
    (MemberTextField.motherName, 'motherName'),
    (MemberTextField.spouseName, 'spouseName'),
    (MemberTextField.nationalId, 'nationalId'),
    (MemberTextField.smartCard, 'smartCard'),
    (MemberTextField.birthCertificateNo, 'birthCertificate'),
    (MemberTextField.tinCertificate, 'tin'),
    (MemberTextField.contactNo, 'contactNoOwn'),
    (MemberTextField.mobileNumber, 'mobileNumber'),
    (MemberTextField.passbookNo, 'passbookNo'),
    (MemberTextField.verificationNote, 'verificationNote'),
    (MemberTextField.remarks, 'memberRemarks'),
    (MemberTextField.identifierName, 'identifierName'),
    (MemberTextField.relationWith, 'relationWithIdentifier'),
    (MemberTextField.incomeType, 'incomeType'),
    (MemberTextField.residentialHouseArea, 'residentialHouseArea'),
    (MemberTextField.arableLandArea, 'arableLandArea'),
  ];

  /// Whole-number fields — counts and taka — and their payload keys.
  static const _numberKeys = [
    (MemberTextField.familyMember, 'totalFamilyMember'),
    (MemberTextField.children, 'totalChildren'),
    (MemberTextField.admissionFee, 'admissionFee'),
    (MemberTextField.passbookFee, 'passbookFee'),
    (MemberTextField.compulsorySavingsTarget, 'securitySavingTarget'),
    (MemberTextField.volunteerSavingsTarget, 'volunteerSavingTarget'),
    (MemberTextField.initialSavingsAmount, 'initialSavingAmountCompulsury'),
    (MemberTextField.incomeAmount, 'incomeAmt'),
    (MemberTextField.totalIncome, 'totalIncome'),
  ];

  static const _lookupKeys = [
    (MemberLookup.occupation, 'occupationId'),
    (MemberLookup.academicQualification, 'academicQualificationId'),
    (MemberLookup.authorizedPerson, 'authorizedEmployeeId'),
    (MemberLookup.referenceMember, 'referenceMemberId'),
  ];

  final GroupRow? group;

  /// Free-text entry, keyed by [MemberTextField].
  final Map<MemberTextField, String> text;

  final MemberDropdownOption? maritalStatus;
  final MemberDropdownOption? gender;

  /// Picked dates, keyed by [MemberDateField].
  final Map<MemberDateField, DateTime> dates;

  /// Server-sourced lookups (occupation, academic qualification, authorized
  /// person, reference member), keyed by [MemberLookup].
  final Map<MemberLookup, MemberDropdownOption> lookups;

  /// Address cascade selections, keyed by [MemberAddressSlot] — an address side
  /// crossed with a level.
  final Map<MemberAddressSlot, MemberDropdownOption> locations;

  /// Attached file paths, keyed by [MemberFileField].
  final Map<MemberFileField, String> files;

  final bool sameAsPresent;
  final bool isRenter;
  final bool previouslyLoanReceiver;
  final bool relatedToOtherProgram;
  final bool memberOfOtherOrganization;

  // --- Field accessors ----------------------------------------------------
  //
  // Each returns null for blank input, so a field the officer left empty is
  // dropped from the payload rather than sent as `""`. `memberName` is the one
  // exception and is commented where it is read.

  String? _text(MemberTextField field) {
    final value = text[field]?.trim();
    return (value == null || value.isEmpty) ? null : value;
  }

  String? get memberName => _text(MemberTextField.memberName);
  String? get fatherName => _text(MemberTextField.fatherName);
  String? get motherName => _text(MemberTextField.motherName);
  String? get spouseName => _text(MemberTextField.spouseName);
  String? get nationalId => _text(MemberTextField.nationalId);
  String? get smartCard => _text(MemberTextField.smartCard);
  String? get birthCertificateNo => _text(MemberTextField.birthCertificateNo);
  String? get tin => _text(MemberTextField.tinCertificate);
  String? get contactNo => _text(MemberTextField.contactNo);
  String? get mobileNumber => _text(MemberTextField.mobileNumber);
  String? get passbookNo => _text(MemberTextField.passbookNo);
  String? get verificationNote => _text(MemberTextField.verificationNote);
  String? get remarks => remarksOption?.text ?? _text(MemberTextField.remarks);
  String? get identifierName => _text(MemberTextField.identifierName);
  String? get relationWith => _text(MemberTextField.relationWith);
  String? get incomeType => _text(MemberTextField.incomeType);
  String? get residentialHouseArea => _text(MemberTextField.residentialHouseArea);
  String? get arableLandArea => _text(MemberTextField.arableLandArea);

  /// Collected and currently discarded — the payload has no field for it.
  /// Kept so the entry is preserved while the server's name for it is unknown.
  String? get location => _text(MemberTextField.location);

  /// Count fields, sent as integers. Non-numeric input is dropped rather than
  /// throwing, matching what the form did.
  int? get totalFamilyMember =>
      int.tryParse(_text(MemberTextField.familyMember) ?? '');
  int? get totalChildren => int.tryParse(_text(MemberTextField.children) ?? '');

  /// Monetary fields, as whole taka.
  ///
  /// The DTO types these as integers and a decimal string (`400.0`) is refused
  /// with a validation 400, so the value is rounded here. The officer can type
  /// `400.50`; the server sees `401`.
  int? _money(MemberTextField field) {
    final value = double.tryParse(_text(field) ?? '');
    return value?.round();
  }

  int? get admissionFee => _money(MemberTextField.admissionFee);
  int? get passbookFee => _money(MemberTextField.passbookFee);
  int? get securitySavingTarget => _money(MemberTextField.compulsorySavingsTarget);
  int? get volunteerSavingTarget =>
      _money(MemberTextField.volunteerSavingsTarget);
  int? get initialSavingAmount => _money(MemberTextField.initialSavingsAmount);
  int? get incomeAmount => _money(MemberTextField.incomeAmount);
  int? get totalIncome => _money(MemberTextField.totalIncome);

  DateTime? get dateOfBirth => dates[MemberDateField.dateOfBirth];
  DateTime? get admissionDate => dates[MemberDateField.admissionDate];

  MemberDropdownOption? get occupation => lookups[MemberLookup.occupation];
  MemberDropdownOption? get academicQualification =>
      lookups[MemberLookup.academicQualification];
  MemberDropdownOption? get authorizedPerson =>
      lookups[MemberLookup.authorizedPerson];
  MemberDropdownOption? get referenceMember => lookups[MemberLookup.referenceMember];
  MemberDropdownOption? get remarksOption => lookups[MemberLookup.remarks];

  // --- Address helpers ----------------------------------------------------

  /// The selection for one level of one address side, or null.
  MemberDropdownOption? locationAt(
    MemberAddressSide side,
    MemberLocationLevel level,
  ) =>
      locations[MemberAddressSlot(side, level)];

  /// A location id for the present address.
  int? presentId(MemberLocationLevel level) =>
      locationAt(MemberAddressSide.present, level)?.value;

  /// A location id for the permanent address, or the present one when the
  /// officer ticked "same as present".
  int? permanentId(MemberLocationLevel level) => sameAsPresent
      ? presentId(level)
      : locationAt(MemberAddressSide.permanent, level)?.value;

  /// The first present-address level the officer has yet to pick, or null when
  /// the whole chain is complete. The server refuses a member without this chain.
  ///
  /// Country is skipped — see [MemberLocationLevel.isSelectable]. It is carried
  /// on the form and sent in the payload, but there is no control to fill it in,
  /// so counting it as missing would refuse every save over a field the officer
  /// cannot reach.
  MemberLocationLevel? get firstMissingPresentLevel {
    for (final level in MemberLocationLevel.values) {
      if (!level.isSelectable) continue;
      if (locationAt(MemberAddressSide.present, level) == null) return level;
    }
    return null;
  }

  /// Concatenates one side's selections and its free-text home location into
  /// the line the member API returns alongside the location IDs.
  ///
  /// When the permanent address is the present one, the *present* selections
  /// are what belong on the permanent line — the permanent ones may never have
  /// been filled at all.
  String? addressLine(MemberAddressSide side) {
    final parts = <String>[];
    for (final level in MemberLocationLevel.values) {
      final text = locationAt(side, level)?.text;
      if (text != null && text.isNotEmpty) parts.add(text);
    }
    final home = _text(side.textField);
    if (home != null) parts.add(home);
    return parts.isEmpty ? null : parts.join(', ');
  }

  /// The address line the payload sends for the permanent side, honouring
  /// "same as present".
  String? get permanentAddressLine =>
      addressLine(sameAsPresent ? MemberAddressSide.present : MemberAddressSide.permanent);

  /// Whole years between [dateOfBirth] and [on] — the age the member reports at
  /// admission. Null until a date of birth is picked.
  ///
  /// [on] is the transaction date rather than the device clock, so backdating
  /// the working date moves the age with it.
  int? ageInYears(DateTime on) {
    final dob = dateOfBirth;
    if (dob == null) return null;
    var age = on.year - dob.year;
    final birthdayAhead =
        on.month < dob.month || (on.month == dob.month && on.day < dob.day);
    if (birthdayAhead) age--;
    return age;
  }

  // --- Copying ------------------------------------------------------------

  MemberFormValues copyWith({
    GroupRow? group,
    Map<MemberTextField, String>? text,
    MemberDropdownOption? maritalStatus,
    MemberDropdownOption? gender,
    Map<MemberDateField, DateTime>? dates,
    Map<MemberLookup, MemberDropdownOption>? lookups,
    Map<MemberAddressSlot, MemberDropdownOption>? locations,
    Map<MemberFileField, String>? files,
    bool? sameAsPresent,
    bool? isRenter,
    bool? previouslyLoanReceiver,
    bool? relatedToOtherProgram,
    bool? memberOfOtherOrganization,
  }) {
    return MemberFormValues(
      group: group ?? this.group,
      text: text ?? this.text,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      gender: gender ?? this.gender,
      dates: dates ?? this.dates,
      lookups: lookups ?? this.lookups,
      locations: locations ?? this.locations,
      files: files ?? this.files,
      sameAsPresent: sameAsPresent ?? this.sameAsPresent,
      isRenter: isRenter ?? this.isRenter,
      previouslyLoanReceiver:
          previouslyLoanReceiver ?? this.previouslyLoanReceiver,
      relatedToOtherProgram: relatedToOtherProgram ?? this.relatedToOtherProgram,
      memberOfOtherOrganization:
          memberOfOtherOrganization ?? this.memberOfOtherOrganization,
    );
  }

  @override
  List<Object?> get props => [
        group,
        text,
        maritalStatus,
        gender,
        dates,
        lookups,
        locations,
        files,
        sameAsPresent,
        isRenter,
        previouslyLoanReceiver,
        relatedToOtherProgram,
        memberOfOtherOrganization,
      ];
}

/// Which of the two addresses a slot belongs to.
enum MemberAddressSide {
  present(MemberTextField.presentHomeLocation),
  permanent(MemberTextField.permanentHomeLocation);

  const MemberAddressSide(this.textField);

  /// The free-text "home location" field that sits under this side's cascade.
  final MemberTextField textField;

  bool get isPermanent => this == MemberAddressSide.permanent;
}

/// One cell of the address grid: a side crossed with a level.
///
/// The form stored these as `Map<String, MemberDropdownOption?>` keyed by
/// strings like `present_district`; a key with a typo in it would have produced
/// a silently missing address on the server.
///
/// Equality is written out rather than inherited from `Equatable` so the type
/// qualifies as a constant map key — a `const` lookup table of the twelve
/// slots is then possible, and a value class used as a key should not cost a
/// props-list walk on every lookup.
class MemberAddressSlot {
  const MemberAddressSlot(this.side, this.level);

  final MemberAddressSide side;
  final MemberLocationLevel level;

  @override
  bool operator ==(Object other) =>
      other is MemberAddressSlot &&
      other.side == side &&
      other.level == level;

  @override
  int get hashCode => Object.hash(side, level);

  @override
  String toString() => '${side.name}_${level.wireName}';
}

/// Every free-text field on the form.
///
/// Named rather than keyed by string, so the widget, the payload and the
/// validator all reference one declaration.
enum MemberTextField {
  memberName,
  fatherName,
  motherName,
  spouseName,
  nationalId,
  smartCard,
  birthCertificateNo,
  tinCertificate,
  contactNo,
  mobileNumber,
  passbookNo,
  verificationNote,
  remarks,
  identifierName,
  relationWith,
  incomeType,
  familyMember,
  children,
  residentialHouseArea,
  arableLandArea,

  /// Collected by the form and read by nothing — see [MemberFormValues.location].
  location,
  admissionFee,
  passbookFee,
  compulsorySavingsTarget,
  volunteerSavingsTarget,
  initialSavingsAmount,
  incomeAmount,
  totalIncome,
  presentHomeLocation,
  permanentHomeLocation,
}

/// The two dates the form holds. Both are rendered by a date picker rather than
/// typed, so they are stored as `DateTime` and never as text.
enum MemberDateField { admissionDate, dateOfBirth }

/// The server-sourced dropdowns that are not part of the location cascade.
enum MemberLookup {
  occupation,
  academicQualification,
  authorizedPerson,
  referenceMember,
  remarks,
}

/// The four attachment slots. Their names match the create payload's image
/// fields, so a picked file reaches the right field without a second mapping.
enum MemberFileField {
  memberImg,
  signatureImg,
  nidFrontImg,
  nidBackImg;
}

/// A queued member rebuilt for editing, with what could not be restored.
class QueuedMemberForm {
  const QueuedMemberForm({
    required this.values,
    this.missingPhotos = const {},
    this.labelsMissing = false,
  });

  final MemberFormValues values;

  /// Photos whose files are no longer on the device.
  final Set<MemberFileField> missingPhotos;

  /// True when a lookup or location id is kept without its label — the form
  /// was opened without the server's lookup lists.
  final bool labelsMissing;
}
