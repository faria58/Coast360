import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// A readable trace of collection uploads, for checking by hand whether the
/// upload works: which adapter ran, exactly what was sent, exactly what the
/// server answered, and what the app did with each queued entry.
///
/// Every line starts with `[UPLOAD]`, so it can be picked out of the console:
///
/// ```
/// flutter run …            # in the run console
/// adb logcat | grep UPLOAD # from a connected device
/// ```
///
/// Debug builds only — never in release. Payloads carry no secrets (no token,
/// no password), and the bearer header stays redacted by the network logger.
abstract final class UploadLog {
  static const _tag = '[UPLOAD]';

  static void line(String message) {
    if (!kDebugMode) return;
    for (final part in message.split('\n')) {
      debugPrint('$_tag $part');
    }
    developer.log(message, name: 'upload');
  }

  /// Pretty-printed JSON, or the value as text when it is not JSON.
  static String json(Object? value) {
    try {
      return const JsonEncoder.withIndent('  ').convert(value);
    } catch (_) {
      return '$value';
    }
  }
}
