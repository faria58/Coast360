# Authentication & session · #F-01

**Status: Live.**

## Purpose

Gets a field officer into the offline-first app and keeps their session alive for a shift that outlasts the token (observed lifetime 3h20m). Signed-out → splash → dashboard is the whole boundary the router enforces.

## Screens & routes

- Splash (`/`) — shows while `AuthCubit.restore()` resolves the stored session.
- Login (`/login`) — `admin` shows a reason when the session ended involuntarily (`sessionExpired`).
- Everywhere else is gated by `redirect` on `AuthCubit` state (`config/router/router.dart`), driven by `refreshListenable` so an async token loss bounces the officer out mid-route.

## Key files

- `features/authentication/domain/usecases/login_usecase.dart`
- `features/authentication/data/repositories/auth_repository_impl.dart` — implements **both** `AuthRepository` and `SessionRenewer`; two `as:` bindings are registered in `data/auth_module.dart` (injectable honours only one per class).
- `features/authentication/domain/entities/module_access.dart` — `OfficerModule` / `MobileFeature` / `ModuleAccess`.
- `core/network/token_store.dart`, `core/network/session_renewer.dart`, `core/network/auth_interceptor.dart`, `core/network/auth_challenge_retry_interceptor.dart`.
- `core/di/network_module.dart`, `core/network/api_config.dart`.

## How it works

1. `POST account/login` (port 800) with `{userId, password}`. A wrong password returns **HTTP 404** with the real reason in the envelope — `callApi` reads the envelope's `statusCode`, so this becomes a normal server failure, not a "route missing".
2. The login returns **two JWTs**: `token` and `authToken`. The raw `token` is kept as `StoredSession.rawToken`.
3. The session is re-scoped via `GET account/RefreshTokenWithModuleMenu` (authToken in the `Authorization` header, login token in the query). The returned token is `StoredSession.token`, scoped to a module + role (Micro Finance 4 when present, else the first module with a role). This is the token the `member/*` endpoints validate.
4. Both are persisted in `flutter_secure_storage`. The officer profile (non-secret) goes to SharedPreferences to keep splash off the keystore path.

## API interactions

| Call | Port | Token | Notes |
| --- | --- | --- | --- |
| `POST account/login` | 800 | none | wrong password = HTTP 404 envelope |
| `GET account/RefreshTokenWithModuleMenu` | 800 | `authToken` header + login token in query | mints module-scoped token + carries `TransactionDate` |

**Never collapse the two tokens.** The data API (802) validates the raw login `rawToken`; the member API (800) validates the module-scoped `token`. Send the wrong one and you get 401 **"The signature key was not found"** in the body.

## Business rules & invariants

- **Module access gates visibility only, not actions** — no Add/Edit/View/approve flags exist in the login response (Blocker 3).
- **Logout and re-login wipe the device.** `TokenStore.clear()` clears only the session; `AuthRepositoryImpl.logout()` and sign-in as a different officer call `AppDatabase.clearAllData()` (see M-11). The sign-out confirmation warns with the pending count *and amount* (`ScaffoldWithNavigation._confirmSignOut`).
- **A cold start adopts the backend's `TransactionDate`** as the working date in the background; silent mid-shift renewals never overwrite a deliberately backdated date.
- **No refresh endpoint exists** — renewal re-authenticates with stored credentials, which is why the password lives in encrypted storage and nowhere else.
- The raw token never leaves the module handshake unencrypted; Dio logs are redacted via `redactLogLine` (`core/di/network_module.dart`).

## Tests

- `features/authentication/login_response_test.dart` (real `login_response.json` fixture), `auth_repository_impl_test.dart`, `module_access_test.dart`, `logout_wipes_data_test.dart`, `core/network/auth_interceptor_test.dart`, `core/network/network_module_test.dart` (redaction).

## Vendor dependencies

- Blocker 3 — per-action permissions absent (stops approvals, not login).
- Blocker 9 — which token is canonical and whether a refresh endpoint exists.