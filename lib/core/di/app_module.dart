import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@module
abstract class AppModule {
  /// Awaited during startup so the splash screen can read the cached profile
  /// synchronously rather than flashing a login screen it will immediately
  /// navigate away from.
  @preResolve
  @lazySingleton
  Future<SharedPreferences> get preferences => SharedPreferences.getInstance();
}
