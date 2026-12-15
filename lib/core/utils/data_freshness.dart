import '../../config/l10n/app_localizations.dart';

/// How stale a register's downloaded data is.
///
/// The app holds a snapshot. The server keeps moving: a member can pay at the
/// branch counter, a loan can be rescheduled, someone can be transferred — none
/// of which this device hears about until the next sync. Collecting against an
/// old snapshot is how an officer ends up taking the wrong amount.
///
/// This cannot be solved on the device, because the device does not know what
/// changed. What it can do is say plainly how old its figures are, so the
/// officer decides with the facts in front of them.
enum DataFreshness {
  /// Synced within the working session. Normal.
  fresh,

  /// Old enough that a counter payment or an adjustment could have landed since.
  ageing,

  /// Yesterday's data or older. Dues are likely wrong.
  stale,

  /// Never downloaded.
  none;

  /// Chosen against how the branch actually operates: postings happen through
  /// the working day, so anything older than a few hours may already disagree
  /// with the ledger, and anything from a previous day almost certainly does.
  static const Duration ageingAfter = Duration(hours: 6);
  static const Duration staleAfter = Duration(hours: 18);

  static DataFreshness of(DateTime? lastSyncedAt, {DateTime? now}) {
    if (lastSyncedAt == null) return DataFreshness.none;

    final age = (now ?? DateTime.now()).difference(lastSyncedAt);
    if (age >= staleAfter) return DataFreshness.stale;
    if (age >= ageingAfter) return DataFreshness.ageing;
    return DataFreshness.fresh;
  }

  bool get needsAttention => this != DataFreshness.fresh;

  /// Human phrasing for how old the data is — "3 hours ago", not a timestamp
  /// the officer has to subtract from the current time themselves.
  ///
  /// Takes the localisations rather than returning English: this string is read
  /// by an officer who may have the app in Bangla, and plural forms differ
  /// between the two languages.
  static String describeAge(
    DateTime lastSyncedAt, {
    required AppLocalizations l10n,
    DateTime? now,
  }) {
    final age = (now ?? DateTime.now()).difference(lastSyncedAt);

    if (age.inMinutes < 1) return l10n.ageJustNow;
    if (age.inMinutes < 60) return l10n.ageMinutes(age.inMinutes);
    if (age.inHours < 24) return l10n.ageHours(age.inHours);
    return l10n.ageDays(age.inDays);
  }
}
