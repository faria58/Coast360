import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'core/di/injection.dart';
import 'core/services/push_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Loads locale date symbols. AppDate pins its own formatters to `en`, but
  // Material's own date picker renders in the active locale and needs these.
  await initializeDateFormatting();

  await configureDependencies();

  // Notifications are a convenience, not a startup requirement: a project
  // misconfiguration must never stop an officer opening the offline app.
  try {
    await PushNotificationService.initialize();
  } catch (error, stackTrace) {
    debugPrint('[FCM] initialization skipped: $error');
    debugPrint('$stackTrace');
  }

  runApp(const CoastMfiApp());
}
