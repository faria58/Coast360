import 'dart:convert';

import 'package:coast_mfi/core/database/app_database.dart';
import 'package:coast_mfi/features/member_entry/data/models/member_dropdowns.dart';
import 'package:coast_mfi/features/member_entry/domain/entities/member_entry_payload.dart';
import 'package:coast_mfi/features/member_entry/domain/entities/member_form.dart';
import 'package:coast_mfi/features/member_entry/domain/entities/member_validation.dart';
import 'package:coast_mfi/features/member_entry/domain/entities/member_vocabularies.dart';
import 'package:flutter_test/flutter_test.dart';

/// Rebuilding a queued member for the Sync screen's edit.
///
/// The queue stores the payload, not the form, so the edit is only safe if
/// reading it back and sending it again produces exactly what was queued.
void main() {
  const group = GroupRow(id: 7, registerId: 1, name: 'Branch');

  MemberDropdownOption opt(int value, String text) =>
      MemberDropdownOption(value: value, text: text);

  final lookups = <String, List<MemberDropdownOption>>{
    'occupation': [opt(3, 'Small business')],
    'academicQualification': [opt(4, 'SSC')],
    'authorizedPerson': [opt(9001, 'Officer One')],
    'referenceMember': [opt(514, '03120 - Rina Akter')],
  };

  MemberAddressSlot present(MemberLocationLevel l) =>
      MemberAddressSlot(MemberAddressSide.present, l);
  MemberAddressSlot permanent(MemberLocationLevel l) =>
      MemberAddressSlot(MemberAddressSide.permanent, l);

  MemberFormValues fullForm({Map<MemberFileField, String> files = const {}}) =>
      MemberFormValues(
        group: group,
        text: const {
          MemberTextField.memberName: 'Rahima Begum',
          MemberTextField.fatherName: 'Karim Mia',
          MemberTextField.motherName: 'Sahera Khatun',
          MemberTextField.spouseName: 'Abul Kashem',
          MemberTextField.nationalId: '19901234567890123',
          MemberTextField.contactNo: '01712345678',
          MemberTextField.mobileNumber: '01812345678',
          MemberTextField.passbookNo: 'PB-77',
          MemberTextField.remarks: 'New member',
          MemberTextField.identifierName: 'Jamal',
          MemberTextField.relationWith: 'Brother',
          MemberTextField.incomeType: 'Business',
          MemberTextField.familyMember: '5',
          MemberTextField.children: '2',
          MemberTextField.admissionFee: '20',
          MemberTextField.passbookFee: '10',
          MemberTextField.compulsorySavingsTarget: '50',
          MemberTextField.initialSavingsAmount: '100',
          MemberTextField.incomeAmount: '8000',
          MemberTextField.totalIncome: '12000',
          MemberTextField.presentHomeLocation: 'House 12, Kolatoli',
          MemberTextField.permanentHomeLocation: 'Old house',
        },
        maritalStatus: const MemberDropdownOption(
          value: 0,
          code: 'M',
          text: 'Married',
        ),
        gender: const MemberDropdownOption(
          value: 0,
          code: 'F',
          text: 'Female',
        ),
        dates: {
          MemberDateField.admissionDate: DateTime(2026, 8, 3),
          MemberDateField.dateOfBirth: DateTime(1990, 5, 17),
        },
        lookups: {
          MemberLookup.occupation: opt(3, 'Small business'),
          MemberLookup.academicQualification: opt(4, 'SSC'),
          MemberLookup.authorizedPerson: opt(9001, 'Officer One'),
          MemberLookup.referenceMember: opt(514, '03120 - Rina Akter'),
        },
        locations: {
          present(MemberLocationLevel.country): opt(1, 'Bangladesh'),
          present(MemberLocationLevel.division): opt(2, 'Chattogram'),
          present(MemberLocationLevel.district): opt(21, 'Cox\'s Bazar'),
          present(MemberLocationLevel.upazila): opt(211, 'Ramu'),
          present(MemberLocationLevel.union): opt(2111, 'Fatekharkul'),
          present(MemberLocationLevel.village): opt(21111, 'Hajirpara'),
          permanent(MemberLocationLevel.country): opt(1, 'Bangladesh'),
          permanent(MemberLocationLevel.division): opt(3, 'Dhaka'),
        },
        files: files,
        previouslyLoanReceiver: true,
        memberOfOtherOrganization: true,
      );

  Map<String, dynamic> queued(MemberFormValues form) =>
      jsonDecode(
            jsonEncode(
              MemberEntryPayload.fromForm(
                form,
                fallbackEmployeeId: 4899,
              ).toJson(),
            ),
          )
          as Map<String, dynamic>;

  test('[TASK-003] T01 read back and re-sent, the payload is identical', () {
    final json = queued(
      fullForm(files: const {MemberFileField.memberImg: '/tmp/photo.jpg'}),
    );

    final rebuilt = MemberFormValues.fromPayload(
      json,
      groups: const [group],
      lookups: lookups,
      fileExists: (_) => true,
    );
    final again = MemberEntryPayload.fromForm(
      rebuilt.values,
      fallbackEmployeeId: 4899,
    ).toJson();

    expect(jsonDecode(jsonEncode(again)), json);
    expect(rebuilt.labelsMissing, isFalse);
  });

  test('the same holds with no lookups loaded — ids and address survive', () {
    final json = queued(fullForm());

    final rebuilt = MemberFormValues.fromPayload(
      json,
      groups: const [group],
      fileExists: (_) => true,
    );

    expect(
      jsonDecode(
        jsonEncode(
          MemberEntryPayload.fromForm(
            rebuilt.values,
            fallbackEmployeeId: 4899,
          ).toJson(),
        ),
      ),
      json,
    );
    // Location names come back from the address line, offline.
    expect(
      rebuilt.values.locations[present(MemberLocationLevel.upazila)]?.text,
      'Ramu',
    );
    expect(
      rebuilt.values.text[MemberTextField.presentHomeLocation],
      'House 12, Kolatoli',
    );
  });

  test(
    '[TASK-003] T02 gender and marital status come back from their codes',
    () {
      final json = queued(fullForm())
        ..['gender'] = 'F'
        ..['maritalStatus'] = 'W';

      final values = MemberFormValues.fromPayload(json).values;

      expect(values.gender?.wireCode, 'F');
      expect(values.maritalStatus?.wireCode, 'W');
    },
  );

  test(
    '[TASK-003] T03 a photo the device no longer has is reported, not kept',
    () {
      final json = queued(
        fullForm(
          files: const {
            MemberFileField.memberImg: '/gone/photo.jpg',
            MemberFileField.signatureImg: '/still/here.jpg',
          },
        ),
      );

      final rebuilt = MemberFormValues.fromPayload(
        json,
        fileExists: (path) => path.startsWith('/still'),
      );

      expect(
        rebuilt.values.files.containsKey(MemberFileField.memberImg),
        isFalse,
      );
      expect(
        rebuilt.values.files[MemberFileField.signatureImg],
        '/still/here.jpg',
      );
      expect(rebuilt.missingPhotos, {MemberFileField.memberImg});
    },
  );

  test(
    '[TASK-003] T04 offline, lookup ids are kept and the form still validates',
    () {
      final json = queued(fullForm());

      final rebuilt = MemberFormValues.fromPayload(json, groups: const [group]);

      final occupation = rebuilt.values.lookups[MemberLookup.occupation]!;
      // The id is kept, and the label the payload carried comes with it, so the
      // queued name is not lost when the lookup lists never loaded.
      expect(occupation.value, 3);
      expect(occupation.text, 'Small business');
      expect(rebuilt.labelsMissing, isFalse);
      expect(
        MemberFormValidator.validate(rebuilt.values, lookupsLoaded: false),
        isEmpty,
      );
    },
  );

  test('a group no longer downloaded keeps its id', () {
    final json = queued(fullForm());

    final values = MemberFormValues.fromPayload(json).values;

    expect(values.group?.id, 7);
  });
}
