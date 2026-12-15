import 'package:intl/intl.dart';

/// Every date conversion in the app goes through here.
///
/// Formats in play and mixing them corrupts data silently:
///
/// | Purpose           | Format       | Example                |
/// |-------------------|--------------|------------------------|
/// | Display           | dd MMM yyyy  | `03 Aug 2026`          |
/// | Request (to API)  | ISO 8601     | `2026-08-03T00:00:00`  |
/// | Member (to API)   | yyyy-MM-dd   | `2026-08-03`           |
/// | Export responses  | ISO 8601     | `2026-06-10T00:00:00`  |
///
/// Both formatters are pinned to the `en` locale on purpose. Under `bn`,
/// [DateFormat] emits Bangla month names and Bangla digits — which would put
/// `০৮/০৩/২০২৬` on the wire and make displayed dates stop matching the
/// vendor's web system. Locale must not change what a date means.
///
/// Dates are stored locally as UTC epoch milliseconds, never as formatted
/// strings, so re-parsing can never depend on which formatter last touched it.
abstract final class AppDate {
  /// `en_US` rather than `en`, and that distinction matters: `en_US` is the one
  /// locale whose date symbols `intl` bundles by default, so these formatters
  /// work without `initializeDateFormatting()` having run. Any other locale tag
  /// throws `LocaleDataException` until initialisation completes — which would
  /// make the outcome depend on startup ordering, and put a crash between an
  /// officer and saving a collection.
  ///
  /// Output is identical to `en` for both patterns.
  static const String _fixedLocale = 'en_US';

  static final DateFormat _display = DateFormat('dd MMM yyyy', _fixedLocale);
  static final DateFormat _request = DateFormat(
    "yyyy-MM-dd'T'HH:mm:ss",
    _fixedLocale,
  );
  static final DateFormat _member = DateFormat('yyyy-MM-dd', _fixedLocale);
  static final DateFormat _legacyMember =
      DateFormat('dd-MMM-yyyy', _fixedLocale);

  /// Parse-only: the old `MM/dd/yyyy` request shape, still read back from any
  /// value already stored by an earlier build.
  static final DateFormat _legacyRequest =
      DateFormat('MM/dd/yyyy', _fixedLocale);
  static final DateFormat _displayDateTime = DateFormat(
    'dd MMM yyyy, h:mm a',
    _fixedLocale,
  );

  /// `03 Aug 2026` — for anything a field officer reads.
  static String display(DateTime date) => _display.format(date);

  /// `08 Sep 2026, 2:30 PM` — for moments rather than calendar days.
  ///
  /// Used where the time of day carries meaning: how stale a register's data
  /// is, or exactly when a collection was recorded. A date alone cannot answer
  /// "did I sync before or after I left the branch this morning?".
  ///
  /// Never used for a working date, which is a calendar day and has no time.
  static String displayDateTime(DateTime moment) =>
      _displayDateTime.format(moment);

  /// `2026-08-03T00:00:00` — the collection upload's `transactionDate`.
  ///
  /// **Verified 06 Oct 2026** by the first real `collection/bulk` POST: the
  /// written spec's `MM/dd/yyyy` (`10/06/2026`) was refused with a 400,
  /// "The JSON value could not be converted to System.Nullable`1[System.DateTime]".
  /// The server binds dates with System.Text.Json, which reads ISO 8601 — the
  /// same shape it sends back in the export. Time is midnight: a working date
  /// is a calendar day, not a moment.
  static String request(DateTime date) => _request.format(dateOnly(date));

  /// `2026-06-10` — for the member-entry payload (`member/add`).
  static String member(DateTime date) => _member.format(date);

  /// The flip side of [member]: reads `yyyy-MM-dd` or legacy `10-Jun-2026` back into a calendar date.
  ///
  /// Returns null for anything else (a bare year, an ISO string, an empty
  /// value), so unwrap it and let the caller decide the fallback.
  static DateTime? tryParseMember(String? value) {
    if (value == null || value.isEmpty) return null;
    final parsed = _member.tryParse(value);
    if (parsed != null && _member.format(parsed) == value) return parsed;
    final legacy = _legacyMember.tryParse(value);
    if (legacy != null &&
        _legacyMember.format(legacy).toLowerCase() == value.toLowerCase()) {
      return legacy;
    }
    return null;
  }

  /// Parses ISO 8601 as returned by `BulkProcess/Export`.
  ///
  /// The API sends local wall-clock timestamps with no zone suffix
  /// (`2026-06-10T00:00:00`). Those are calendar dates, not instants, so they
  /// are read as-is and normalised to a date rather than shifted by a zone.
  static DateTime parseApi(String value) => DateTime.parse(value);

  /// Same as [parseApi] but tolerant of nulls and junk, for export payloads
  /// where a field may be absent.
  static DateTime? tryParseApi(String? value) {
    if (value == null || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }

  /// Parses any known date format received from the API or user:
  /// ISO 8601 (`2026-06-10T00:00:00`), member (`2026-06-10` or `10-Jun-2026`),
  /// request (`06/10/2026`), or display (`10 Jun 2026`).
  static DateTime? tryParseAny(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final trimmed = value.trim();
    final iso = DateTime.tryParse(trimmed);
    if (iso != null) return iso;
    final member = _member.tryParse(trimmed) ?? _legacyMember.tryParse(trimmed);
    if (member != null) return member;
    final req = _request.tryParse(trimmed) ?? _legacyRequest.tryParse(trimmed);
    if (req != null) return req;
    final disp = _display.tryParse(trimmed);
    if (disp != null) return disp;
    return null;
  }

  /// Strips the time component. Collections are stamped with a working *date*;
  /// carrying a time along would make two collections on the same day compare
  /// unequal.
  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// True when both fall on the same calendar day.
  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  // --- Local persistence -------------------------------------------------

  /// Storage form: UTC epoch milliseconds.
  static int toStorage(DateTime date) => date.toUtc().millisecondsSinceEpoch;

  static DateTime fromStorage(int millis) =>
      DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true).toLocal();
}
