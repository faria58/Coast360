import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/app_date.dart';

/// The date collections are recorded against.
///
/// This mirrors the "Set Date" concept in the vendor's web system, and it is
/// **not** simply the device clock. A field officer may enter a route's
/// collections the following morning, or a device may have a wrong system date;
/// either way the transaction date must be the one they chose deliberately.
///
/// Because a wrong working date silently misfiles a whole day of cash, it is
/// displayed in the app bar on every screen rather than buried in settings.
@lazySingleton
class WorkingDateService extends ChangeNotifier {
  WorkingDateService(this._preferences);

  final SharedPreferences _preferences;

  static const _kWorkingDate = 'working_date';
  static const _kServerTransactionDate = 'server_transaction_date';

  DateTime? _cached;
  DateTime? _cachedServerDate;

  /// The chosen working date, defaulting to the server transaction date
  /// if known, or today the first time it is read.
  DateTime get current =>
      _cached ??= _read() ?? serverTransactionDate ?? AppDate.dateOnly(DateTime.now());

  /// The transaction date received from the server (e.g. from BulkProcess/Export).
  DateTime? get serverTransactionDate {
    if (_cachedServerDate != null) return _cachedServerDate;
    final stored = _preferences.getInt(_kServerTransactionDate);
    if (stored == null) return null;
    _cachedServerDate = AppDate.dateOnly(AppDate.fromStorage(stored));
    return _cachedServerDate;
  }

  /// Sets the server transaction date received from the server.
  /// Also sets the active working date so that forms and submissions
  /// default to the server's transaction date.
  Future<void> setServerTransactionDate(DateTime date) async {
    final normalised = AppDate.dateOnly(date);
    _cachedServerDate = normalised;
    await _preferences.setInt(
      _kServerTransactionDate,
      AppDate.toStorage(normalised),
    );
    await set(normalised);
  }

  /// True when the stored date is not today — the officer either chose a past
  /// date deliberately or left the app open overnight. The UI highlights this
  /// rather than silently rolling the date forward.
  bool get isBackdated => !AppDate.isSameDay(current, DateTime.now());

  Future<void> set(DateTime date) async {
    final normalised = AppDate.dateOnly(date);
    if (_cached != null && AppDate.isSameDay(_cached!, normalised)) return;

    _cached = normalised;
    await _preferences.setInt(_kWorkingDate, AppDate.toStorage(normalised));
    notifyListeners();
  }

  /// Called on sign-in: a session that starts on a new day should adopt
  /// the server's transaction date if available, or today's date.
  Future<void> resetToToday() async {
    final serverDate = serverTransactionDate;
    if (serverDate != null) {
      await set(serverDate);
    } else {
      await set(DateTime.now());
    }
  }

  DateTime? _read() {
    final stored = _preferences.getInt(_kWorkingDate);
    if (stored == null) return null;
    return AppDate.dateOnly(AppDate.fromStorage(stored));
  }
}
