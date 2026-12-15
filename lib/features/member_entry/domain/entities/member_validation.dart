import 'package:equatable/equatable.dart';

import 'member_form.dart';
import 'member_vocabularies.dart';

/// A rule the officer has not yet met, in terms the UI can localise.
///
/// The domain cannot produce a message — it has no `BuildContext` and must not
/// reach for `AppLocalizations`. So it reports *what* is wrong and with which
/// values, and the screen turns that into text. This is what makes the rules
/// testable without pumping a widget.
class MemberViolation extends Equatable {
  const MemberViolation({
    required this.step,
    required this.field,
    required this.rule,
    this.expectedDigits,
    this.missingLevel,
  });

  /// The step carrying the offending field, so a save can jump straight to it.
  final MemberStep step;

  /// Which field is at fault.
  final MemberField field;

  /// What is wrong with it.
  final MemberRule rule;

  /// The count a [MemberRule.digitCount] or [MemberRule.phoneLength] violation
  /// is measured against — 17 for the NID, 10 for the smart card, 11 for both
  /// phone numbers. Null for rules that have no count.
  final int? expectedDigits;

  /// For a [MemberField.locationChain] violation, the first level the officer
  /// has to fill in. The screen highlights that picker rather than the whole
  /// chain, and the message names the level.
  ///
  /// Kept separate from [expectedDigits] because it is a level, not a count.
  /// Overloading one field for both would make the call site that reads it a
  /// guess, and the level has to survive being re-read after the officer
  /// touches a later step.
  final MemberLocationLevel? missingLevel;

  @override
  List<Object?> get props =>
      [step, field, rule, expectedDigits, missingLevel];
}

/// The field a [MemberViolation] is about.
enum MemberField {
  memberName,
  fatherName,
  motherName,
  maritalStatus,
  gender,
  dateOfBirth,
  group,
  contactNo,
  mobileNumber,
  nationalId,
  smartCard,
  birthCertificateNo,
  locationChain,
  initialSavingAmount,
}

/// What is wrong with a field.
enum MemberRule {
  /// Nothing entered.
  required,

  /// Wrong number of characters — see [MemberViolation.expectedDigits].
  digitCount,

  /// A phone number that is not 11 characters.
  phoneLength,

  /// A phone number of the right length that does not start `01`.
  phonePrefix,

  /// Age is outside the permitted 22 to 48 range.
  ageRange,
}

/// The length every phone number on the form must be.
const rulePhoneDigits = 11;

/// A Bangladeshi mobile number, as the form has always required it: eleven
/// characters beginning `01`. Applies to both phone fields.
const rulePhonePrefix = '01';

/// Every requirement the form enforces, as pure data.
///
/// The rules here are the ones a `Form.validate()` cannot see, because they
/// either live on a field that is not currently mounted (a previous step) or
/// are a format check the input formatter does not perform. That is why the
/// officer is told about a malformed phone number while still filling in the
/// address step, rather than only when the save is refused.
abstract final class MemberFormValidator {
  /// The exact character count a field must have, or null when it has no count
  /// rule.
  ///
  /// Declared here rather than at each use so the form's live counter, its input
  /// length limiter and the save-time check all read the same number. These
  /// were three separate literals per field, and a fix applied to two of them
  /// still produced a field that would not accept what the validator wanted.
  static int? requiredDigits(MemberField field) => switch (field) {
        MemberField.nationalId => 17,
        MemberField.smartCard => 10,
        MemberField.birthCertificateNo => 17,
        MemberField.contactNo || MemberField.mobileNumber => rulePhoneDigits,
        _ => null,
      };

  /// Violations grouped by the step that owns the offending field.
  ///
  /// [lookupsLoaded] mirrors whether the dropdown tables arrived. Offline the
  /// location chain is not required — the form drops the location ids and
  /// queues locally — so demanding them would make the app unbookable without a
  /// connection, which is the one thing it must never be.
  static Map<MemberStep, List<MemberViolation>> validate(
    MemberFormValues form, {
    required bool lookupsLoaded,
  }) {
    final violations = <MemberStep, List<MemberViolation>>{};
    void add(MemberViolation violation) {
      violations
          .putIfAbsent(violation.step, () => <MemberViolation>[])
          .add(violation);
    }

    void required(MemberStep step, MemberField field) {
      add(MemberViolation(step: step, field: field, rule: MemberRule.required));
    }

    if (form.memberName == null) {
      required(MemberStep.member, MemberField.memberName);
    }
    if (form.fatherName == null) {
      required(MemberStep.member, MemberField.fatherName);
    }
    if (form.motherName == null) {
      required(MemberStep.member, MemberField.motherName);
    }
    if (form.maritalStatus == null) {
      required(MemberStep.member, MemberField.maritalStatus);
    }
    if (form.gender == null) {
      required(MemberStep.member, MemberField.gender);
    }
    if (form.dateOfBirth == null) {
      required(MemberStep.member, MemberField.dateOfBirth);
    } else {
      final age = form.ageInYears(form.admissionDate ?? DateTime.now());
      if (age != null && (age < 22 || age > 48)) {
        add(
          const MemberViolation(
            step: MemberStep.member,
            field: MemberField.dateOfBirth,
            rule: MemberRule.ageRange,
          ),
        );
      }
    }
    if (form.group == null) {
      required(MemberStep.member, MemberField.group);
    }

    // The server refuses a member without its present-address location chain —
    // but only when the lookup lists actually loaded.
    if (lookupsLoaded) {
      final missing = form.firstMissingPresentLevel;
      if (missing != null) {
        add(
          MemberViolation(
            step: MemberStep.address,
            field: MemberField.locationChain,
            rule: MemberRule.required,
            // Names *which* picker to flag, so the screen does not re-derive
            // the first gap and cannot pick a different one.
            missingLevel: missing,
          ),
        );
      }
    }

    // `contactNoOwn` is on the server's required list; `mobileNumber` is not.
    if (form.contactNo == null) {
      required(MemberStep.contact, MemberField.contactNo);
    }
    _checkPhone(form.contactNo, MemberField.contactNo, MemberStep.contact, add);
    _checkPhone(
      form.mobileNumber,
      MemberField.mobileNumber,
      MemberStep.contact,
      add,
    );

    for (final (value, field) in [
      (form.nationalId, MemberField.nationalId),
      (form.smartCard, MemberField.smartCard),
      (form.birthCertificateNo, MemberField.birthCertificateNo),
    ]) {
      _checkDigits(value, field, requiredDigits(field)!, MemberStep.contact, add);
    }

    if (form.initialSavingAmount == null) {
      required(MemberStep.other, MemberField.initialSavingAmount);
    }

    return violations;
  }

  /// The digit-count rules only apply to something actually typed — an empty
  /// field is a missing field, reported by the required check, not a
  /// zero-length violation.
  static void _checkDigits(
    String? value,
    MemberField field,
    int digits,
    MemberStep step,
    void Function(MemberViolation) add,
  ) {
    final text = value?.trim();
    if (text == null || text.isEmpty) return;
    if (text.length != digits) {
      add(
        MemberViolation(
          step: step,
          field: field,
          rule: MemberRule.digitCount,
          expectedDigits: digits,
        ),
      );
    }
  }

  static void _checkPhone(
    String? value,
    MemberField field,
    MemberStep step,
    void Function(MemberViolation) add,
  ) {
    final text = value?.trim();
    if (text == null || text.isEmpty) return;
    if (text.length != rulePhoneDigits) {
      add(
        MemberViolation(
          step: step,
          field: field,
          rule: MemberRule.phoneLength,
          expectedDigits: rulePhoneDigits,
        ),
      );
      return;
    }
    if (!text.startsWith(rulePhonePrefix)) {
      add(
        MemberViolation(
          step: step,
          field: field,
          rule: MemberRule.phonePrefix,
        ),
      );
    }
  }

  /// The step the first violation belongs to, or null when nothing is wrong.
  ///
  /// Used to jump the officer to the step that needs attention rather than
  /// leaving the error on a step they have already scrolled past.
  static MemberStep? firstBadStep(Map<MemberStep, List<MemberViolation>> violations) {
    for (final step in MemberStep.values) {
      if ((violations[step] ?? const <MemberViolation>[]).isNotEmpty) {
        return step;
      }
    }
    return null;
  }
}
