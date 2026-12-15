import 'package:coast_mfi/core/database/app_database.dart';
import 'package:coast_mfi/core/utils/app_date.dart';
import 'package:coast_mfi/features/member_entry/data/data_sources/remote/member_remote_data_source.dart';
import 'package:coast_mfi/features/member_entry/data/models/member_dropdowns.dart';
import 'package:coast_mfi/features/member_entry/domain/entities/member_entry_payload.dart';
import 'package:coast_mfi/features/member_entry/domain/entities/member_form.dart';
import 'package:coast_mfi/features/member_entry/domain/entities/member_vocabularies.dart';
import 'package:flutter_test/flutter_test.dart';

import 'member_dropdown_fixtures.dart';

/// A group row, so a payload can be built. The other fields are irrelevant —
/// only the id reaches the wire.
GroupRow _group(int id) => GroupRow(
      id: id,
      registerId: 1,
      name: 'Branch',
    );

/// A fully-populated form, so each test can break exactly one thing and see
/// only that change.
MemberFormValues _completeForm() => MemberFormValues(
      group: _group(7),
      text: const {
        MemberTextField.memberName: '  Rahima Begum  ',
        MemberTextField.fatherName: 'Karim Mia',
        MemberTextField.motherName: 'Sahera Khatun',
        MemberTextField.spouseName: 'Jamal Uddin',
        MemberTextField.nationalId: '12345678901234567',
        MemberTextField.smartCard: '1234567890',
        MemberTextField.birthCertificateNo: '98765432109876543',
        MemberTextField.tinCertificate: 'TIN-1',
        MemberTextField.contactNo: '01712345678',
        MemberTextField.mobileNumber: '01812345678',
        MemberTextField.passbookNo: 'PB-9',
        MemberTextField.verificationNote: 'checked',
        MemberTextField.remarks: 'ok',
        MemberTextField.identifierName: 'Karim Mia',
        MemberTextField.relationWith: 'Father',
        MemberTextField.incomeType: 'Agriculture',
        MemberTextField.familyMember: '4',
        MemberTextField.children: '2',
        MemberTextField.residentialHouseArea: '1200',
        MemberTextField.arableLandArea: '3.5',
        MemberTextField.admissionFee: '400.0',
        MemberTextField.passbookFee: '250.4',
        MemberTextField.compulsorySavingsTarget: '1000',
        MemberTextField.volunteerSavingsTarget: '500',
        MemberTextField.initialSavingsAmount: '300.6',
        MemberTextField.incomeAmount: '9000.5',
        MemberTextField.totalIncome: '9500',
        MemberTextField.presentHomeLocation: 'House 12, Road 3',
        MemberTextField.permanentHomeLocation: 'Village house',
      },
      maritalStatus: MemberDropdownOptionFixture.married,
      gender: MemberDropdownOptionFixture.female,
      dates: {
        MemberDateField.admissionDate: DateTime(2026, 8, 3),
        MemberDateField.dateOfBirth: DateTime(1994, 2, 14),
      },
      lookups: const {
        MemberLookup.occupation: MemberDropdownOptionFixture.occupation,
        MemberLookup.academicQualification:
            MemberDropdownOptionFixture.qualification,
        MemberLookup.authorizedPerson: MemberDropdownOptionFixture.officer,
        MemberLookup.referenceMember: MemberDropdownOptionFixture.reference,
      },
      locations: {
        MemberAddressSlot(
          MemberAddressSide.present,
          MemberLocationLevel.country,
        ): MemberDropdownOptionFixture.bangladesh,
        MemberAddressSlot(
          MemberAddressSide.present,
          MemberLocationLevel.division,
        ): MemberDropdownOptionFixture.dhaka,
        MemberAddressSlot(
          MemberAddressSide.present,
          MemberLocationLevel.district,
        ): MemberDropdownOptionFixture.savar,
        MemberAddressSlot(
          MemberAddressSide.present,
          MemberLocationLevel.upazila,
        ): MemberDropdownOptionFixture.dhamrai,
        MemberAddressSlot(
          MemberAddressSide.present,
          MemberLocationLevel.union,
        ): MemberDropdownOptionFixture.keraniganj,
        MemberAddressSlot(
          MemberAddressSide.present,
          MemberLocationLevel.village,
        ): MemberDropdownOptionFixture.jahangirnagar,
        MemberAddressSlot(
          MemberAddressSide.permanent,
          MemberLocationLevel.country,
        ): MemberDropdownOptionFixture.bangladesh,
      },
      files: const {
        MemberFileField.memberImg: '/tmp/photo.jpg',
        MemberFileField.signatureImg: '/tmp/sign.png',
        MemberFileField.nidFrontImg: '/tmp/nid-front.jpg',
        MemberFileField.nidBackImg: '/tmp/nid-back.jpg',
      },
      sameAsPresent: false,
      previouslyLoanReceiver: true,
      relatedToOtherProgram: false,
      memberOfOtherOrganization: true,
    );

void main() {
  group('MemberEntryPayload.fromForm', () {
    test('writes every contract field, in the contract order', () {
      final json = MemberEntryPayload.fromForm(
        _completeForm(),
        fallbackEmployeeId: 4899,
      ).toJson();

      // The key set is the contract. A field added or renamed on the entity
      // fails here rather than at the server.
      expect(json.keys.toList(), MemberRemoteDataSource.expectedWireKeys);
    });

    test('every key the payload produces matches expectedWireKeys', () {
      final json = MemberEntryPayload.fromForm(
        _completeForm(),
        fallbackEmployeeId: 4899,
      ).toJson();

      final unexpected = json.keys
          .where((key) => !MemberRemoteDataSource.expectedWireKeys.contains(key))
          .toList();

      expect(
        unexpected,
        isEmpty,
        reason: 'these keys are unexpected by the server: $unexpected',
      );
    });

    test('the wire list has no entries the payload never produces', () {
      final json = MemberEntryPayload.fromForm(
        _completeForm(),
        fallbackEmployeeId: 4899,
      ).toJson();

      final orphaned = MemberRemoteDataSource.expectedWireKeys
          .where((key) => !json.containsKey(key))
          .toList();

      expect(
        orphaned,
        isEmpty,
        reason: 'these expected keys are missing from the payload: $orphaned',
      );
    });

    test('a few spellings, pinned against the server contract spelling', () {
      expect(MemberRemoteDataSource.expectedWireKeys, contains('BirthYear'));
      expect(MemberRemoteDataSource.expectedWireKeys, isNot(contains('birthYear')));
      expect(
        MemberRemoteDataSource.expectedWireKeys,
        contains('initialSavingAmountCompulsury'),
      );
      expect(MemberRemoteDataSource.expectedWireKeys, contains('tin'));
      expect(
        MemberRemoteDataSource.expectedWireKeys,
        contains('relatedOtherProgram'),
      );
    });

    test('trims text and drops a blank field entirely', () {
      final form = _completeForm().copyWith(
        text: {
          ..._completeForm().text,
          MemberTextField.memberName: '  Rahima Begum  ',
          MemberTextField.remarks: '   ',
        },
      );
      final json = MemberEntryPayload.fromForm(
        form,
        fallbackEmployeeId: 4899,
      ).toJson();

      expect(json['memberName'], 'Rahima Begum');
      expect(json['memberRemarks'], isNull);
    });

    test('memberRemarks sends the integer value of selected remark option', () {
      final form = _completeForm().copyWith(
        lookups: {
          ..._completeForm().lookups,
          MemberLookup.remarks: const MemberDropdownOption(
            value: 1,
            text: 'Freedom_Fighter',
          ),
        },
      );
      final json = MemberEntryPayload.fromForm(
        form,
        fallbackEmployeeId: 4899,
      ).toJson();

      expect(json['memberRemarks'], 1);
    });

    test('memberName falls back to empty rather than null', () {
      // The server requires it, and the validator blocks the submit before it
      // can be absent — but the key must still be a string if it ever is.
      final form = _completeForm().copyWith(
        text: {..._completeForm().text}..remove(MemberTextField.memberName),
      );
      final json = MemberEntryPayload.fromForm(
        form,
        fallbackEmployeeId: 4899,
      ).toJson();
      expect(json['memberName'], '');
    });

    test('dates go out in their expected format', () {
      final json = MemberEntryPayload.fromForm(
        _completeForm(),
        fallbackEmployeeId: 4899,
      ).toJson();
      expect(json['admissionDate'], '2026-08-03');
      expect(json['dateOfBirth'], '1994-02-14');
      // Not the MM/dd/yyyy the collection endpoints are assumed to want.
      expect(json['admissionDate'], isNot(AppDate.request(DateTime(2026, 8, 3))));
    });

    test('money is whole taka, because a decimal string is refused', () {
      final json = MemberEntryPayload.fromForm(
        _completeForm(),
        fallbackEmployeeId: 4899,
      ).toJson();
      expect(json['admissionFee'], 400);
      expect(json['passbookFee'], 250);
      expect(json['initialSavingAmountCompulsury'], 301);
      expect(json['incomeAmt'], 9001);
      expect(json['totalIncome'], isA<int>());
    });

    test('an absent money field is null, not zero', () {
      final text = {..._completeForm().text}..remove(MemberTextField.admissionFee);
      final json = MemberEntryPayload.fromForm(
        _completeForm().copyWith(text: text),
        fallbackEmployeeId: 4899,
      ).toJson();
      expect(json['admissionFee'], isNull);
    });

    test('age is whole years against the transaction date', () {
      final json = MemberEntryPayload.fromForm(
        _completeForm(),
        fallbackEmployeeId: 4899,
      ).toJson();
      // Born 14 Feb 1994, transaction 3 Aug 2026 — the birthday has passed.
      expect(json['age'], 32);
    });

    test('age counts down when the birthday has not happened yet', () {
      final form = _completeForm().copyWith(
        dates: {
          MemberDateField.admissionDate: DateTime(2026, 1, 10),
          MemberDateField.dateOfBirth: DateTime(1994, 6, 1),
        },
      );
      final json = MemberEntryPayload.fromForm(
        form,
        fallbackEmployeeId: 4899,
      ).toJson();
      expect(json['age'], 31);
    });

    test('marital status and gender carry their API letters', () {
      final json = MemberEntryPayload.fromForm(
        _completeForm(),
        fallbackEmployeeId: 4899,
      ).toJson();
      expect(json['maritalStatus'], 'M');
      expect(json['gender'], 'F');
    });

    test('every marital and gender letter is the one the form always sent', () {
      // Unverified against the server, but changing one silently would corrupt
      // real members, so the whole set is pinned.
      expect(
        MemberMaritalStatus.values.map((s) => s.code).toList(),
        ['M', 'U', 'W', 'D', 'O'],
      );
      expect(
        MemberGender.values.map((s) => s.code).toList(),
        ['M', 'F', 'O'],
      );
    });

    test('the authorized person falls back to the officer, then to zero', () {
      final text = {..._completeForm().text};

      // Chosen authorized person wins over the logged-in officer.
      final chosen = MemberEntryPayload.fromForm(
        _completeForm(),
        fallbackEmployeeId: 4899,
      );
      expect(
        chosen.authorizedEmployeeId,
        MemberDropdownOptionFixture.officer.value,
      );

      // Nothing chosen, officer known.
      final withoutLookup = _completeForm().copyWith(
        lookups: {..._completeForm().lookups}
          ..remove(MemberLookup.authorizedPerson),
      );
      expect(
        MemberEntryPayload.fromForm(
          withoutLookup,
          fallbackEmployeeId: 4899,
        ).authorizedEmployeeId,
        4899,
      );

      // Neither: 0 rather than null, so the field is always present.
      expect(
        MemberEntryPayload.fromForm(withoutLookup, fallbackEmployeeId: null)
            .authorizedEmployeeId,
        0,
      );
      expect(text, isNotEmpty);
    });

    test('attachment paths ride as their own image fields', () {
      final json = MemberEntryPayload.fromForm(
        _completeForm(),
        fallbackEmployeeId: 4899,
      ).toJson();
      expect(json['memberImg'], '/tmp/photo.jpg');
      expect(json['signatureImg'], '/tmp/sign.png');
      expect(json['nidFrontImg'], '/tmp/nid-front.jpg');
      expect(json['nidBackImg'], '/tmp/nid-back.jpg');
    });

    test('isRenter forwards what the form selects', () {
      final defaultJson = MemberEntryPayload.fromForm(
        _completeForm(),
        fallbackEmployeeId: 4899,
      ).toJson();
      expect(defaultJson['isRenter'], isFalse);

      final rentedJson = MemberEntryPayload.fromForm(
        _completeForm().copyWith(isRenter: true),
        fallbackEmployeeId: 4899,
      ).toJson();
      expect(rentedJson['isRenter'], isTrue);
    });

    test('the location text is collected but the payload has no slot for it', () {
      // Documented rather than fixed: the officer can type a location, and it
      // does not reach the server. If the vendor's field name is ever supplied
      // this test is where the change lands.
      final form = _completeForm().copyWith(
        text: {
          ..._completeForm().text,
          MemberTextField.location: 'Somewhere',
        },
      );
      final json = MemberEntryPayload.fromForm(
        form,
        fallbackEmployeeId: 4899,
      ).toJson();
      expect(form.location, 'Somewhere');
      expect(
        json.values,
        isNot(contains('Somewhere')),
        reason: 'no contract field carries the typed location',
      );
    });

    test('count fields are integers, and junk is dropped not thrown', () {
      final json = MemberEntryPayload.fromForm(
        _completeForm(),
        fallbackEmployeeId: 4899,
      ).toJson();
      expect(json['totalFamilyMember'], 4);
      expect(json['totalChildren'], 2);

      final junk = _completeForm().copyWith(
        text: {..._completeForm().text, MemberTextField.children: 'two'},
      );
      expect(
        MemberEntryPayload.fromForm(junk, fallbackEmployeeId: 4899)
            .toJson()['totalChildren'],
        isNull,
      );
    });
  });

  group('address mirroring', () {
    test('permanent ids are the permanent side when they differ', () {
      final form = _completeForm().copyWith(
        locations: {
          ..._completeForm().locations,
          MemberAddressSlot(
            MemberAddressSide.permanent,
            MemberLocationLevel.division,
          ): MemberDropdownOptionFixture.chittagong,
        },
      );
      final payload = MemberEntryPayload.fromForm(
        form,
        fallbackEmployeeId: 4899,
      );
      final json = payload.toJson();

      expect(
        json['presentDivisionId'],
        MemberDropdownOptionFixture.dhaka.value,
      );
      expect(
        json['permanentDivisionId'],
        MemberDropdownOptionFixture.chittagong.value,
      );
      // The levels the permanent side shares with the present one are its own
      // selections, not copies — the two sides are independent.
      expect(
        json['permanentCountryId'],
        MemberDropdownOptionFixture.bangladesh.value,
      );
    });

    test('a level chosen only on one side does not leak into the other', () {
      // The permanent cascade can be filled in without the present one having
      // been touched. Nothing may fall back across.
      final form = _completeForm().copyWith(
        locations: {
          MemberAddressSlot(
            MemberAddressSide.permanent,
            MemberLocationLevel.village,
          ): MemberDropdownOptionFixture.jahangirnagar,
        },
      );
      final json = MemberEntryPayload.fromForm(
        form,
        fallbackEmployeeId: 4899,
      ).toJson();
      expect(json['permanentVillageId'], isNotNull);
      expect(json['presentVillageId'], isNull);
    });

    test('same as present copies every level and the address line', () {
      final form = _completeForm().copyWith(
        sameAsPresent: true,
        locations: const {},
      );
      final json = MemberEntryPayload.fromForm(
        form,
        fallbackEmployeeId: 4899,
      ).toJson();

      expect(json['permanentCountryId'], json['presentCountryId']);
      expect(json['permanentVillageId'], json['presentVillageId']);
      expect(json['permanentAddress'], json['presentAddress']);
    });

    test('the address line is the levels then the home location', () {
      final json = MemberEntryPayload.fromForm(
        _completeForm(),
        fallbackEmployeeId: 4899,
      ).toJson();
      expect(
        json['presentAddress'],
        'Bangladesh, Dhaka, Savar, Dhamrai, Keraniganj, Jahangirnagar, '
        'House 12, Road 3',
      );
    });

    test('a side with nothing selected sends no address line', () {
      final form = _completeForm().copyWith(
        locations: {
          MemberAddressSlot(
            MemberAddressSide.present,
            MemberLocationLevel.country,
          ): MemberDropdownOptionFixture.bangladesh,
        },
        text: {
          ..._completeForm().text,
          MemberTextField.presentHomeLocation: '   ',
        },
      );
      final json = MemberEntryPayload.fromForm(
        form,
        fallbackEmployeeId: 4899,
      ).toJson();
      expect(json['presentAddress'], 'Bangladesh');
    });

    test('an empty form sends every location id as null, so it queues offline',
        () {
      // The form must stay bookable with no connection: the location chain is
      // unvalidated when the lookups never loaded, and the ids are simply absent.
      final json = MemberEntryPayload.fromForm(
        MemberFormValues.empty,
        fallbackEmployeeId: 4899,
      ).toJson();
      for (final level in MemberLocationLevel.values) {
        expect(json[level.payloadIdKey(permanent: false)], isNull);
      }
    });

    test('the derived payload key names match the contract keys', () {
      // `payloadIdKey` builds twelve key names rather than twelve literals; if
      // the server's capitalisation ever differs, this is where it shows.
      expect(
        MemberLocationLevel.country.payloadIdKey(permanent: false),
        'presentCountryId',
      );
      expect(
        MemberLocationLevel.upazila.payloadIdKey(permanent: true),
        'permanentUpazilaId',
      );
      expect(
        MemberLocationLevel.village.payloadIdKey(permanent: false),
        'presentVillageId',
      );
    });
  });
}
