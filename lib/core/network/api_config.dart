/// Base URLs for the COAST APIs.
///
/// The auth, data and member APIs live on **separately authenticated ports** of
/// the same host. Auth (login, no token) and the member endpoints both sit on
/// port 800 — but while login mints the token, member creation *consumes* it, so
/// they get distinct Dio instances. The data API owns port 802. Keeping the
/// clients apart makes a request landing on the wrong port impossible at a call
/// site.
abstract final class ApiConfig {
  /// Live production host. No staging host has been supplied (proposal
  /// Section 9, item 2), so this is currently the only host that exists —
  /// be deliberate about writes.
  static const String host = 'upakul.coastbd.net';
  // Nuha's local backend, plain HTTP. Swapping to it also needs
  // `usesCleartextTraffic` in the debug manifest — see the base URLs below.
  //static const String host = '192.168.0.68';

  static const int authPort = 800;
  static const int dataPort = 802;

  /// Client identifier the backend expects in the `ClientId` request header.
  /// Sent on every API call (sign-in, sync, member entry).
  static const String clientId = 'MOB-APP-STF';

  /// **HTTPS, not HTTP.** COAST serves TLS on both ports and does not answer
  /// plain HTTP at all — a request to `http://…:800` fails to connect rather
  /// than redirecting, which surfaces as a login that never completes. Android
  /// blocks cleartext independently (targetSdk 36, no `usesCleartextTraffic`),
  /// so `http` cannot work on device even against a host that would accept it.
  /// Pointing at a plain-HTTP LAN box therefore needs a manifest change too;
  /// do not "fix" a local setup by dropping the `s` here.
  static const String authBaseUrl = 'https://$host:$dataPort/api/v1/';
  static const String dataBaseUrl = 'https://$host:$dataPort/api/v1/';
  static const String memberBaseUrl = 'https://$host:$dataPort/api/v1/';

  /// Injectable instance names for the configured Dio clients.
  ///
  /// [memberClient] reuses [authPort] but carries an [AuthInterceptor] — the
  /// member-creation endpoints on port 800 require a bearer token, unlike the
  /// login endpoint that mints one.
  static const String authClient = 'authClient';
  static const String dataClient = 'dataClient';
  static const String memberClient = 'memberClient';

  /// Observed token lifetime is 3h20m — shorter than a field officer's shift,
  /// so the app re-authenticates rather than letting a session lapse mid-route.
  static const Duration tokenLifetime = Duration(hours: 3, minutes: 20);

  /// Re-authenticate this far before expiry, so a long-running sync started
  /// just under the wire doesn't fail halfway through.
  static const Duration tokenRefreshMargin = Duration(minutes: 10);

  /// A full register export is ~664 KB and takes ~2s; allow generous headroom
  /// for a slow rural connection before giving up.
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(minutes: 2);
}
