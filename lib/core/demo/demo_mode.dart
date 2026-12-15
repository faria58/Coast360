import 'package:flutter/foundation.dart';

/// Demo mode: the whole app runs against bundled data, with no server at all.
///
/// ```
/// flutter run --dart-define=DEMO_DATA=true
/// ```
///
/// Every request on every client is answered on the device by `DemoBackend`
/// (see `demo_interceptor.dart`) — sign-in, the register download, member
/// entry, collection upload. Nothing can reach COAST's production host, so it
/// is safe to save, sync and create members freely. Airplane mode still behaves
/// as offline, so the outbox can be tested too.
///
/// Never on in a release build, whatever the define says.
const bool demoMode = !kReleaseMode && bool.fromEnvironment('DEMO_DATA');
