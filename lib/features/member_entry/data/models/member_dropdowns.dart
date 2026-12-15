/// The value types the member-form lookups decode into.
///
/// These are plain immutable data with no Dio or database knowledge, which is
/// why they live apart from the data source that fetches them: the form
/// selections in `domain/entities/member_form.dart` hold them, and a domain
/// entity should not have to reach into a transport class for a value type.
///
/// The JSON decoding sits alongside the fields rather than in a mapper class —
/// it is three short factories, and separating them would only add indirection.
library;

/// One option from a member dropdown list. The API returns these as
/// `{value, text, selected}` triples.
class MemberDropdownOption {
  const MemberDropdownOption({
    required this.value,
    required this.text,
    this.code,
    this.selected = false,
  });

  final int value;
  final String text;
  final String? code;

  /// The server's own pre-fill hint. Exactly one option in a list may carry it,
  /// and the web form would have started with that one selected.
  final bool selected;

  /// The code to send over the wire (e.g. 'M', 'U', 'F', 'T', 'O').
  String get wireCode {
    if (code != null && code!.isNotEmpty) return code!;
    if (value != 0) return value.toString();
    return text;
  }

  static MemberDropdownOption? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final rawValue = json['value'] ??
        json['id'] ??
        json['Value'] ??
        json['Id'] ??
        json['code'] ??
        json['Code'];
    final text = (json['text'] ??
            json['name'] ??
            json['remarks'] ??
            json['remark'] ??
            json['Text'] ??
            json['Name'] ??
            json['Remarks'] ??
            json['Remark'] ??
            json['description'] ??
            json['Description'] ??
            '')
        .toString()
        .trim();
    if (text.isEmpty && rawValue == null) return null;

    final intVal = rawValue is num
        ? rawValue.toInt()
        : int.tryParse(rawValue?.toString() ?? '');
    final code =
        (json['code'] ?? json['Code'] ?? (intVal == null ? rawValue : null))
            ?.toString();

    return MemberDropdownOption(
      value: intVal ?? 0,
      code: code,
      text: text.isEmpty ? (code ?? '') : text,
      selected: (json['selected'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'value': (code != null && int.tryParse(code!) == null) ? code : value,
        'text': text,
        if (code != null) 'code': code,
        'selected': selected,
      };

  @override
  bool operator ==(Object other) =>
      other is MemberDropdownOption &&
      other.value == value &&
      other.code == code &&
      other.text == text;

  @override
  int get hashCode => Object.hash(value, code, text);

  @override
  String toString() => 'MemberDropdownOption($value, $text)';
}

/// The lookup lists for the member form plus the defaults the backend sends
/// alongside them. An all-absent config simply leaves the form's fee fields
/// empty — nothing is assumed, values only ever come off the wire.
class MemberDropdownData {
  const MemberDropdownData({
    this.categories = const {},
    this.defaults = const MemberFormDefaults(),
  });

  final Map<String, List<MemberDropdownOption>> categories;
  final MemberFormDefaults defaults;

  factory MemberDropdownData.fromJson(Map<String, dynamic> json) {
    final rawCategories = json['categories'] as Map<String, dynamic>? ?? {};
    final categories = <String, List<MemberDropdownOption>>{};
    rawCategories.forEach((key, list) {
      if (list is List) {
        categories[key] = list
            .map(MemberDropdownOption.fromJson)
            .whereType<MemberDropdownOption>()
            .toList();
      }
    });
    final rawDefaults = json['defaults'] as Map<String, dynamic>?;
    final defaults = rawDefaults != null
        ? MemberFormDefaults.fromJson(rawDefaults)
        : const MemberFormDefaults();
    return MemberDropdownData(categories: categories, defaults: defaults);
  }

  Map<String, dynamic> toJson() => {
        'categories': {
          for (final entry in categories.entries)
            entry.key: entry.value.map((o) => o.toJson()).toList(),
        },
        'defaults': defaults.toJson(),
      };
}

/// Scalar member-form defaults that `getAllDropDownData` may carry, keyed by
/// the member API's own field names.
class MemberFormDefaults {
  const MemberFormDefaults({
    this.admissionFee,
    this.passbookFee,
    this.securitySavingTarget,
    this.volunteerSavingTarget,
    this.presentCountryId,
  });

  final int? admissionFee;
  final int? passbookFee;
  final int? securitySavingTarget;
  final int? volunteerSavingTarget;
  final int? presentCountryId;

  factory MemberFormDefaults.fromJson(Map<String, dynamic> json) =>
      MemberFormDefaults(
        admissionFee: json['admissionFee'] as int?,
        passbookFee: json['passbookFee'] as int?,
        securitySavingTarget: json['securitySavingTarget'] as int?,
        volunteerSavingTarget: json['volunteerSavingTarget'] as int?,
        presentCountryId: json['presentCountryId'] as int?,
      );

  Map<String, dynamic> toJson() => {
        'admissionFee': admissionFee,
        'passbookFee': passbookFee,
        'securitySavingTarget': securitySavingTarget,
        'volunteerSavingTarget': volunteerSavingTarget,
        'presentCountryId': presentCountryId,
      };
}
