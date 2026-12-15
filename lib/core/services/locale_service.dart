import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The app's display language.
///
/// Chosen on the login screen rather than buried in settings: a field officer
/// picks their language once, on the first screen they ever see, and should not
/// have to sign in through a language they cannot read to go and change it.
///
/// Note this switches UI text only. Member names, group names and loan
/// components come from the server in English, and dates and amounts stay in
/// Latin digits by design — they have to match the paper register and the web
/// system.
@lazySingleton
class LocaleService extends ChangeNotifier {
  LocaleService(this._preferences);

  final SharedPreferences _preferences;

  static const _key = 'app_locale';
  static const supported = [Locale('en'), Locale('bn')];

  Locale? _cached;

  /// Null means follow the device setting.
  Locale? get locale {
    if (_cached != null) return _cached;
    final code = _preferences.getString(_key);
    if (code == null) return null;
    return _cached = Locale(code);
  }

  bool get isBangla => locale?.languageCode == 'bn';

  /// The label shown on the toggle — each language named in itself, so it is
  /// legible to whoever is looking for it.
  static String labelFor(Locale locale) => switch (locale.languageCode) {
    'bn' => 'বাংলা',
    _ => 'English',
  };

  String get currentLabel => labelFor(locale ?? const Locale('en'));

  Future<void> set(Locale locale) async {
    if (_cached?.languageCode == locale.languageCode) return;
    _cached = locale;
    await _preferences.setString(_key, locale.languageCode);
    notifyListeners();
  }
}
