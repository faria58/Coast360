import 'package:coast_mfi/core/database/app_database.dart';
import 'package:coast_mfi/features/member_entry/data/models/member_dropdowns.dart';
import 'package:coast_mfi/features/member_entry/domain/entities/member_form.dart';
import 'package:coast_mfi/features/member_entry/domain/entities/member_validation.dart';
import 'package:coast_mfi/features/member_entry/domain/entities/member_vocabularies.dart';
import 'package:flutter_test/flutter_test.dart';

import 'member_dropdown_fixtures.dart';

/// A form that passes every rule, so each test can break exactly one thing.
MemberFormValues _validForm() {
  final allPresent = <MemberAddressSlot, MemberDropdownOption>{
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
  };

  return MemberFormValues(
    group: GroupRow(id: 7, registerId: 1, name: 'Branch'),
    text: const {
      MemberTextField.memberName: 'Rahima Begum',
      MemberTextField.fatherName: 'Karim Mia',
      MemberTextField.motherName: 'Sahera Khatun',
      MemberTextField.nationalId: '12345678901234567',
      MemberTextField.smartCard: '1234567890',
      MemberTextField.birthCertificateNo: '98765432109876543',
      MemberTextField.contactNo: '01712345678',
      MemberTextField.mobileNumber: '01812345678',
      MemberTextField.initialSavingsAmount: '500',
    },
    maritalStatus: MemberDropdownOptionFixture.married,
    gender: MemberDropdownOptionFixture.female,
    dates: {
      MemberDateField.admissionDate: DateTime(2026, 8, 3),
      MemberDateField.dateOfBirth: DateTime(1994, 2, 14),
    },
    locations: allPresent,
  );
}

Map<MemberStep, List<MemberViolation>> _validate(
  MemberFormValues form, {
  bool lookupsLoaded = true,
}) =>
    MemberFormValidator.validate(form, lookupsLoaded: lookupsLoaded);

List<MemberViolation> _for(
  Map<MemberStep, List<MemberViolation>> violations,
  MemberStep step,
) =>
    violations[step] ?? const [];

bool _has(
  List<MemberViolation> violations,
  MemberField field, [
  MemberRule? rule,
]) =>
    violations.any((v) => v.field == field && (rule == null || v.rule == rule));

void main() {
  test('a complete form has no violations', () {
    expect(_validate(_validForm()), isEmpty);
  });

  group('required fields', () {
    test('every required field is reported when the form is empty', () {
      final violations = _validate(MemberFormValues.empty);

      // Each requirement is paired with the step that owns it, so a rule that
      // moves to the wrong step fails here rather than mis-routing the officer.
      for (final (step, field) in [
        (MemberStep.member, MemberField.memberName),
        (MemberStep.member, MemberField.fatherName),
        (MemberStep.member, MemberField.motherName),
        (MemberStep.member, MemberField.maritalStatus),
        (MemberStep.member, MemberField.gender),
        (MemberStep.member, MemberField.dateOfBirth),
        (MemberStep.member, MemberField.group),
        (MemberStep.contact, MemberField.contactNo),
        (MemberStep.other, MemberField.initialSavingAmount),
      ]) {
        expect(
          _has(_for(violations, step), field, MemberRule.required),
          isTrue,
          reason: '$field should be required on $step',
        );
      }
    });

    test('whitespace is not an entry', () {
      final form = _validForm().copyWith(
        text: {..._validForm().text, MemberTextField.memberName: '   '},
      );
      expect(
        _has(
          _for(_validate(form), MemberStep.member),
          MemberField.memberName,
          MemberRule.required,
        ),
        isTrue,
      );
    });

    test('mobileNumber is optional, contactNo is not', () {
      // The server's required list names `contactNoOwn`; `mobileNumber` is not
      // on it, so an officer without a second number can still save.
      final form = _validForm().copyWith(
        text: {..._validForm().text}..remove(MemberTextField.mobileNumber),
      );
      final violations = _validate(form);
      expect(
        _has(_for(violations, MemberStep.contact), MemberField.mobileNumber),
        isFalse,
      );
      expect(violations, isEmpty);
    });
  });

  group('the location chain', () {
    MemberFormValues withoutPresentLevel(MemberLocationLevel level) {
      final locations = {..._validForm().locations}
        ..remove(
          MemberAddressSlot(MemberAddressSide.present, level),
        );
      return _validForm().copyWith(locations: locations);
    }

    test('an incomplete chain is a violation on the address step', () {
      final violations = _validate(withoutPresentLevel(MemberLocationLevel.district));
      expect(
        _has(
          _for(violations, MemberStep.address),
          MemberField.locationChain,
          MemberRule.required,
        ),
        isTrue,
      );
    });

    test('the violation names the first gap, not an arbitrary one', () {
      // Levels are ordered division → village (country is not required), so
      // with division and upazila missing the violation must point at
      // division — the topmost level the officer actually has to pick.
      final locations = {..._validForm().locations}
        ..remove(
          MemberAddressSlot(
            MemberAddressSide.present,
            MemberLocationLevel.division,
          ),
        );
      final violations = _validate(_validForm().copyWith(locations: locations));
      final violation = _for(violations, MemberStep.address).single;
      expect(violation.missingLevel, MemberLocationLevel.division);
      // The level is a level, not a digit count.
      expect(violation.expectedDigits, isNull);
    });

    test('the country level is not required, only filled in', () {
      // The country is not a picker — it comes from the server's defaults and
      // is displayed read-only. An officer must not be sent back to the address
      // step for a country they were never able to choose.
      final violations = _validate(withoutPresentLevel(
        MemberLocationLevel.country,
      ));
      expect(_for(violations, MemberStep.address), isEmpty);
    });

    test('country is not offered as a pickable level', () {
      // The gate on the widget side, kept next to the rule it mirrors: if this
      // ever flips back, the cascade shows a field the form then ignores.
      expect(
        MemberLocationLevel.values.where((l) => l.isSelectable),
        isNot(contains(MemberLocationLevel.country)),
      );
    });

    test('an incomplete permanent chain is not a violation', () {
      // Only the present address is required. The permanent side is often the
      // present one, or left for the back office.
      final violations = _validate(_validForm());
      expect(_for(violations, MemberStep.address), isEmpty);
    });

    test('offline, an absent chain is not a violation', () {
      // The form has to stay bookable with no connection. When the lookups
      // never arrived the location fields are simply absent from the payload
      // and the member is queued locally — demanding them would make the app
      // unusable in exactly the situation it exists for.
      final form = _validForm().copyWith(locations: const {});
      expect(
        _validate(form, lookupsLoaded: false),
        isEmpty,
      );
    });
  });

  group('digit counts', () {
    test('a national id that is not 17 digits is refused', () {
      final form = _validForm().copyWith(
        text: {..._validForm().text, MemberTextField.nationalId: '123'},
      );
      final violations = _for(_validate(form), MemberStep.contact);
      final violation = violations.firstWhere(
        (v) => v.field == MemberField.nationalId,
      );
      expect(violation.rule, MemberRule.digitCount);
      expect(violation.expectedDigits, 17);
    });

    test('a smart card that is not 10 digits is refused', () {
      final form = _validForm().copyWith(
        text: {..._validForm().text, MemberTextField.smartCard: '123456789012'},
      );
      final violation = _for(_validate(form), MemberStep.contact)
          .firstWhere((v) => v.field == MemberField.smartCard);
      expect(violation.expectedDigits, 10);
    });

    test('a birth certificate that is not 17 digits is refused', () {
      final form = _validForm().copyWith(
        text: {
          ..._validForm().text,
          MemberTextField.birthCertificateNo: '1234',
        },
      );
      final violation = _for(_validate(form), MemberStep.contact)
          .firstWhere((v) => v.field == MemberField.birthCertificateNo);
      expect(violation.expectedDigits, 17);
    });

    test('an empty optional id is a missing field, not a length error', () {
      // `_checkDigits` returns early on blank input, so an officer who has
      // simply not reached the smart card is not told it is the wrong length.
      final form = _validForm().copyWith(
        text: {..._validForm().text}..remove(MemberTextField.smartCard),
      );
      final violations = _for(_validate(form), MemberStep.contact);
      expect(
        _has(violations, MemberField.smartCard, MemberRule.digitCount),
        isFalse,
      );
      expect(violations, isEmpty);
    });
  });

  group('phone numbers', () {
    test('a number that is not 11 digits is a length error', () {
      final form = _validForm().copyWith(
        text: {..._validForm().text, MemberTextField.contactNo: '0171234567'},
      );
      final violation = _for(_validate(form), MemberStep.contact)
          .firstWhere((v) => v.field == MemberField.contactNo);
      expect(violation.rule, MemberRule.phoneLength);
      expect(violation.expectedDigits, 11);
    });

    test('eleven digits not starting 01 is a prefix error', () {
      final form = _validForm().copyWith(
        text: {..._validForm().text, MemberTextField.contactNo: '17123456789'},
      );
      final violation = _for(_validate(form), MemberStep.contact)
          .firstWhere((v) => v.field == MemberField.contactNo);
      expect(violation.rule, MemberRule.phonePrefix);
    });

    test('both phone fields are checked, not just the required one', () {
      // A malformed mobile is reported even though the field is optional, so
      // the officer hears about it while still on the contact step.
      final form = _validForm().copyWith(
        text: {..._validForm().text, MemberTextField.mobileNumber: '0171234567'},
      );
      final violation = _for(_validate(form), MemberStep.contact)
          .firstWhere((v) => v.field == MemberField.mobileNumber);
      expect(violation.rule, MemberRule.phoneLength);
    });

    test('a wrong-length number is not also reported as a bad prefix', () {
      // One message per field. Two would push the real problem out of the
      // five shown.
      final form = _validForm().copyWith(
        text: {..._validForm().text, MemberTextField.contactNo: '123'},
      );
      final violations = _for(_validate(form), MemberStep.contact)
          .where((v) => v.field == MemberField.contactNo);
      expect(violations, hasLength(1));
      expect(violations.single.rule, MemberRule.phoneLength);
    });
  });

  group('firstBadStep', () {
    test('returns null when nothing is wrong', () {
      expect(MemberFormValidator.firstBadStep(_validate(_validForm())), isNull);
    });

    test('picks the earliest step, in form order', () {
      // Both the member and the address step have problems; the officer should
      // land on member, not on whichever happened to be added last.
      final form = _validForm().copyWith(
        text: {..._validForm().text}..remove(MemberTextField.memberName),
        locations: const {},
      );
      final violations = _validate(form);
      expect(
        _for(violations, MemberStep.member),
        isNotEmpty,
      );
      expect(_for(violations, MemberStep.address), isNotEmpty);
      expect(
        MemberFormValidator.firstBadStep(violations),
        MemberStep.member,
      );
    });

    test('an empty violation map is not a violation', () {
      expect(
        MemberFormValidator.firstBadStep({
          MemberStep.member: const [],
        }),
        isNull,
      );
    });
  });

  group('marital status and gender', () {
    test('a selection is never a violation', () {
      final statuses = [
        MemberDropdownOptionFixture.married,
        MemberDropdownOptionFixture.unmarried,
        const MemberDropdownOption(value: 0, code: 'W', text: 'Widowed'),
        const MemberDropdownOption(value: 0, code: 'D', text: 'Divorced'),
      ];
      final genders = [
        MemberDropdownOptionFixture.male,
        MemberDropdownOptionFixture.female,
        const MemberDropdownOption(value: 0, code: 'T', text: 'Transgender'),
      ];
      for (final status in statuses) {
        for (final gender in genders) {
          final form = _validForm().copyWith(
            maritalStatus: status,
            gender: gender,
          );
          expect(_validate(form), isEmpty, reason: '$status / $gender');
        }
      }
    });
  });

  group('age range (22 to 48)', () {
    test('age 22 and age 48 pass validation', () {
      final admission = DateTime(2026, 8, 3);

      final form22 = _validForm().copyWith(
        dates: {
          MemberDateField.admissionDate: admission,
          MemberDateField.dateOfBirth: DateTime(2004, 8, 3), // age 22
        },
      );
      expect(_validate(form22), isEmpty);

      final form48 = _validForm().copyWith(
        dates: {
          MemberDateField.admissionDate: admission,
          MemberDateField.dateOfBirth: DateTime(1978, 8, 3), // age 48
        },
      );
      expect(_validate(form48), isEmpty);
    });

    test('age below 22 violates MemberRule.ageRange', () {
      final form = _validForm().copyWith(
        dates: {
          MemberDateField.admissionDate: DateTime(2026, 8, 3),
          MemberDateField.dateOfBirth: DateTime(2005, 8, 3), // age 21
        },
      );
      final violations = _validate(form);
      expect(
        _has(
          _for(violations, MemberStep.member),
          MemberField.dateOfBirth,
          MemberRule.ageRange,
        ),
        isTrue,
      );
    });

    test('age above 48 violates MemberRule.ageRange', () {
      final form = _validForm().copyWith(
        dates: {
          MemberDateField.admissionDate: DateTime(2026, 8, 3),
          MemberDateField.dateOfBirth: DateTime(1977, 8, 3), // age 49
        },
      );
      final violations = _validate(form);
      expect(
        _has(
          _for(violations, MemberStep.member),
          MemberField.dateOfBirth,
          MemberRule.ageRange,
        ),
        isTrue,
      );
    });
  });
}
