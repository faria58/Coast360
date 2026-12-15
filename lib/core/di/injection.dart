import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'injection.config.dart';

final GetIt getIt = GetIt.instance;

/// Which upload adapter is bound.
///
/// **Every build uploads to the real server by default** (`prod`, the
/// `collection/bulk` route) — debug builds included, by Riadul's decision on
/// 06 Oct 2026. There is no test server, so a debug sync writes real
/// collections for real members on COAST's production system.
///
/// The local mock (`dev`) is kept only as an explicit opt-in, e.g. for
/// demonstrating the queue without writing anything:
///
/// ```
/// flutter run --dart-define=MOCK_UPLOAD=true
/// ```
const bool useMockUpload = bool.fromEnvironment('MOCK_UPLOAD');

@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: true,
  asExtension: true,
)
Future<void> configureDependencies() async =>
    getIt.init(environment: useMockUpload ? Environment.dev : Environment.prod);
