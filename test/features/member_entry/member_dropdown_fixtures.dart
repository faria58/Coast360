import 'package:coast_mfi/features/member_entry/data/models/member_dropdowns.dart';

/// The dropdown options the member-form tests build a complete form from.
///
/// Fixed values with no `selected` flag: defaults and pre-selection are the
/// use case's concern, and a fixture that varied them would make every payload
/// assertion read as if it were testing a default rather than a mapping.
abstract final class MemberDropdownOptionFixture {
  static const occupation = MemberDropdownOption(value: 4, text: 'Farmer');
  static const qualification = MemberDropdownOption(
    value: 2,
    text: 'Primary',
  );
  static const officer = MemberDropdownOption(value: 4899, text: 'R. Officer');
  static const reference = MemberDropdownOption(value: 514, text: 'J. Member');

  static const married = MemberDropdownOption(
    value: 0,
    code: 'M',
    text: 'Married',
  );
  static const unmarried = MemberDropdownOption(
    value: 0,
    code: 'U',
    text: 'Unmarried',
  );
  static const female = MemberDropdownOption(
    value: 0,
    code: 'F',
    text: 'Female',
  );
  static const male = MemberDropdownOption(
    value: 0,
    code: 'M',
    text: 'Male',
  );

  static const bangladesh = MemberDropdownOption(value: 1, text: 'Bangladesh');
  static const dhaka = MemberDropdownOption(value: 3, text: 'Dhaka');
  static const chittagong = MemberDropdownOption(
    value: 5,
    text: 'Chittagong',
  );
  static const savar = MemberDropdownOption(value: 30, text: 'Savar');
  static const dhamrai = MemberDropdownOption(value: 301, text: 'Dhamrai');
  static const keraniganj = MemberDropdownOption(
    value: 3011,
    text: 'Keraniganj',
  );
  static const jahangirnagar = MemberDropdownOption(
    value: 30112,
    text: 'Jahangirnagar',
  );
}
