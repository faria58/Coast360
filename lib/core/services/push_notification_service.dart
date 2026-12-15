
import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';

abstract final class PushNotificationService {
  static StreamSubscription<String>? _registrationSubscription;
  static StreamSubscription<RemoteMessage>? _messageSubscription;
  static StreamSubscription<RemoteMessage>? _openedSubscription;

  /// The Firebase Installation ID for this app install, set once FCM
  /// registration completes. Null until then (or if registration fails).
  static String? _installationId;

  /// Current Firebase Installation ID, if available. Sent to the backend at
  /// sign-in so it can target this device with notifications.
  static String? get installationId => _installationId;

  static Future<void> initialize() async {
    FirebaseMessaging.onBackgroundMessage(
      _firebaseMessagingBackgroundHandler,
    );

    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Do not block app startup for notification registration.
    unawaited(_subscribe());
  }

  static Future<void> _subscribe() async {
    final messaging = FirebaseMessaging.instance;

    try {
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      debugPrint('[FCM] Permission: ${settings.authorizationStatus}');

      // Listen before registering.
      _registrationSubscription = messaging.onRegistered.listen(
            (fid) {
          _installationId = fid;
          debugPrint('[FCM] REGISTRATION SUCCESS');
          debugPrint('[FCM] Installation ID: $fid');
        },
        onError: (Object error, StackTrace stackTrace) {
          debugPrint('[FCM] Registration stream error: $error');
          debugPrint('$stackTrace');
        },
      );

      debugPrint('[FCM] Starting registration...');

      await messaging.register();

      debugPrint('[FCM] register() completed successfully.');

      _messageSubscription = FirebaseMessaging.onMessage.listen(
        _onForegroundMessage,
      );

      _openedSubscription = FirebaseMessaging.onMessageOpenedApp.listen(
        _onMessageOpened,
      );

      final initialMessage = await messaging.getInitialMessage();

      if (initialMessage != null) {
        _onMessageOpened(initialMessage);
      }
    } catch (error, stackTrace) {
      debugPrint('[FCM] Subscription failed: $error');
      debugPrint('$stackTrace');
    }
  }

  static void _onForegroundMessage(RemoteMessage message) {
    final notification = message.notification;

    debugPrint(
      '[FCM] Foreground: '
          '${notification?.title ?? '(no title)'} - '
          '${notification?.body ?? '(no body)'}',
    );
  }

  static void _onMessageOpened(RemoteMessage message) {
    debugPrint('[FCM] Notification opened: ${message.messageId}');
  }
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(
    RemoteMessage message,
    ) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  debugPrint('[FCM] Background message: ${message.messageId}');
}
