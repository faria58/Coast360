import 'package:json_annotation/json_annotation.dart';

/// Reads a number that the API may send as either a JSON number or a string.
///
/// This is not defensive programming for its own sake — the live export really
/// does mix the two. Group 81 in register 1 returns:
///
/// ```json
/// {"groupId": 81, "groupName": "082 - SNP-1", "longitude": "19", "latitude": "21"}
/// ```
///
/// while every other group sends `null`. A straight `as double?` cast throws on
/// that row, which would abort the whole register's sync — 418 members lost
/// because one group's coordinate was typed into the wrong column upstream.
///
/// Unparseable values become null rather than raising: a bad coordinate is not
/// a reason to fail a sync the officer depends on.
class LenientDouble implements JsonConverter<double?, Object?> {
  const LenientDouble();

  @override
  double? fromJson(Object? json) => switch (json) {
    null => null,
    final num value => value.toDouble(),
    final String value => double.tryParse(value.trim()),
    _ => null,
  };

  @override
  Object? toJson(double? value) => value;
}

/// Reads an integer the API may send as a number or a string.
///
/// The login response is inconsistent about this within a single payload:
///
/// ```json
/// "personal": { "userId": "4899", "employeeId": 605, "office_id": 93 }
/// "modules":  [ { "module_id": 1, "role_id": "18" } ]
/// ```
///
/// `userId` and `role_id` are quoted; `employeeId`, `office_id` and `module_id`
/// are not. A straight `as int?` cast throws on the quoted ones, which fails the
/// entire login — the user sees "could not read the server response" and cannot
/// sign in at all.
class LenientInt implements JsonConverter<int?, Object?> {
  const LenientInt();

  @override
  int? fromJson(Object? json) => switch (json) {
    null => null,
    final int value => value,
    final num value => value.toInt(),
    // Tolerates "4899" and, defensively, "4899.0".
    final String value =>
      int.tryParse(value.trim()) ?? double.tryParse(value.trim())?.toInt(),
    _ => null,
  };

  @override
  Object? toJson(int? value) => value;
}

/// Reads `role_id`, which is a **set of ids in a scalar-looking field**.
///
/// Observed values in one login response:
///
/// ```json
/// { "module_id": 1, "role_id": "18"    }
/// { "module_id": 6, "role_id": "22,31" }
/// ```
///
/// Most modules carry a single quoted id; the Accounts module carries two,
/// comma-separated. Treating this as one integer parses `"18"` correctly and
/// silently yields nothing for `"22,31"` — so the officer's roles on that
/// module vanish without any error. It is modelled as a list precisely so the
/// multi-role case cannot be lost.
class RoleIds implements JsonConverter<List<int>, Object?> {
  const RoleIds();

  @override
  List<int> fromJson(Object? json) => switch (json) {
    null => const [],
    final int value => [value],
    final num value => [value.toInt()],
    final String value =>
      value
          .split(',')
          .map((part) => int.tryParse(part.trim()))
          .nonNulls
          .toList(),
    final List<Object?> values =>
      values.map(const LenientInt().fromJson).nonNulls.toList(),
    _ => const [],
  };

  @override
  Object? toJson(List<int> value) => value.join(',');
}

/// [LenientDouble] for a field that must not be null.
///
/// Used for a loan's `due`, which is the figure the collection sheet pre-fills
/// from. A malformed value falls back to 0 rather than aborting the register's
/// sync. That trade-off is deliberate but not free: a member whose due silently
/// reads ৳0.00 would be under-collected, so the officer's paper register stays
/// the backstop. If this fallback ever fires in practice it should be reported
/// to the vendor rather than absorbed.
class LenientRequiredDouble implements JsonConverter<double, Object?> {
  const LenientRequiredDouble();

  @override
  double fromJson(Object? json) => const LenientDouble().fromJson(json) ?? 0;

  @override
  Object? toJson(double value) => value;
}

/// [LenientInt] for a field that must not be null.
class LenientRequiredInt implements JsonConverter<int, Object?> {
  const LenientRequiredInt();

  @override
  int fromJson(Object? json) => const LenientInt().fromJson(json) ?? 0;

  @override
  Object? toJson(int value) => value;
}

