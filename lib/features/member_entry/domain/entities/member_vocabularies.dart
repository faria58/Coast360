/// The closed vocabularies the member form is built from.
///
/// Each one replaces a parallel set of `String` constants that the form used to
/// carry, where a label, a wire code and a field key were kept in step by hand.
/// Two of these are the reason the mapping was fragile: `maritalStatus` and
/// `gender` were translated to their API letter by looking the *displayed,
/// localised* label up in a list, so reordering a label in an ARB file would
/// silently change the code sent to the server. Here the code travels with the
/// value and cannot drift from it.
///
/// [MemberStep], [MemberLocationLevel], [MemberMaritalStatus] and [MemberGender]
/// are each declared below.
library;

/// The five screens the form is filled in, in order.
///
/// The order of [values] is the order the officer walks them, so the step
/// tabs, the segmented bar and the Next/Back buttons all index off it rather
/// than keeping their own list. `firstBadStep` walks it in the same order, so
/// "the earliest problem" is defined by this list and nowhere else.
enum MemberStep {
  /// Photo, signature and the two NID scans (captured first for OCR auto-fill).
  images('images'),

  /// Names, parents, marital status, gender, date of birth, age, group.
  member('member'),

  /// The identifier numbers and the two phone fields.
  contact('contact'),

  /// Present and permanent address.
  address('address'),

  /// Occupation, fees, savings targets, income, land and the declaration boxes.
  other('other');

  const MemberStep(this.tag);

  /// The stable identifier used for the section lookup and violation grouping.
  /// Kept so nothing outside this file depends on the spelling.
  final String tag;
}

/// One level of the address cascade, country down to village.
///
/// [parent] is the level a child branches from: district comes out of the
/// chosen division, upazila out of the district, and so on. Country and
/// division are static lists from `getAllDropDownData`, so they have no parent.
enum MemberLocationLevel {
  country('country'),
  division('division'),
  district('district'),
  upazila('upazila'),
  union('union'),
  village('village');

  const MemberLocationLevel(this.wireName);

  /// The key this level is stored and sent under.
  final String wireName;

  /// The level this one branches from, or null for a static list.
  MemberLocationLevel? get parent => switch (this) {
        MemberLocationLevel.country || MemberLocationLevel.division => null,
        MemberLocationLevel.district => MemberLocationLevel.division,
        MemberLocationLevel.upazila => MemberLocationLevel.district,
        MemberLocationLevel.union => MemberLocationLevel.upazila,
        MemberLocationLevel.village => MemberLocationLevel.union,
      };

  /// True for the two levels served by the static dropdown payload.
  bool get isStatic => parent == null;

  /// True for the levels the officer picks in the address step.
  ///
  /// Country is the exception. It is still held on the form and still travels in
  /// the payload — the server wants `presentCountryId` — but it is filled from
  /// the server's own `getAllDropDownData` default and shown read-only, because
  /// COAST operates in one country and a picker for it can only ever be answered
  /// wrongly. It is therefore not part of the cascade the officer has to finish,
  /// and [MemberFormValues.firstMissingPresentLevel] must not report it: a
  /// required field with no control to fill it in is a dead end.
  bool get isSelectable => this != MemberLocationLevel.country;

  /// The id of this level in the create payload, e.g. `presentDistrictId`.
  ///
  /// The capitalisation is not arbitrary: the server's DTO spells each level
  /// `Country` / `Division` / `District` / `Upazila` / `Union` / `Village`, and
  /// the camel→Pascal map in the data source turns `presentDistrictId` into
  /// `PresentDistrictId`. Deriving the key from the level rather than typing
  /// twelve strings keeps those two lists from falling out of step.
  String payloadIdKey({required bool permanent}) {
    final name = wireName;
    final level = name[0].toUpperCase() + name.substring(1);
    return '${permanent ? 'permanent' : 'present'}${level}Id';
  }
}

/// Marital status, with the single letter the member API stores.
///
/// The letters are **unverified against the server** — no member payload has
/// been accepted end-to-end with a value in every position. They are preserved
/// verbatim from the form's previous positional lookup; change them only
/// against a captured response.
enum MemberMaritalStatus {
  married('M'),
  unmarried('U'),
  widowed('W'),
  divorced('D'),
  other('O');

  const MemberMaritalStatus(this.code);

  final String code;
}

/// Gender, with the letter the member API stores. Also unverified; see
/// [MemberMaritalStatus].
enum MemberGender {
  male('M'),
  female('F'),
  other('O');

  const MemberGender(this.code);

  final String code;
}
