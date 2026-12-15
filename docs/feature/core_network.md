# Network layer · #M-10

**Status: Live.** The seam every other network feature stands on.

## Three Dio clients, not two

Registered as `@Named(ApiConfig.authClient|dataClient|memberClient)` in `core/di/network_module.dart`:

| Client | Port | Bearer | Interceptor |
| --- | --- | --- | --- |
| `authClient` | 800 | — (login mints the token) | none (would be circular) |
| `dataClient` | 802 | `StoredSession.rawToken` | `AuthInterceptor` + `AuthChallengeRetryInterceptor`, both `dataClient: true` |
| `memberClient` | 800 | `StoredSession.token` (module-scoped) | both interceptors, `dataClient: false` |

The two tokens are validated with **different signing keys** — send the wrong one and you get 401 **"The signature key was not found"** in the body. Never collapse the fields; see `token_store.dart` (`StoredSession.token` vs `.rawToken`) and F-01.

## The API does not behave — callApi

`core/network/api_call.dart`, `api_envelope.dart`:

- Every client sets `validateStatus: (_) => true` — a rejected token or a wrong password arrives as a normal `Response`, never a Dio error.
- All requests decide success from the envelope's **`statusCode`**, not the HTTP status (a wrong password is HTTP 404). `callApi` never branches on transport status.
- Legacy reads like `BulkProcess/Export` use `rawClient` (in `api_call.dart`) to sidestep embedded client config; `fetchAllDropdownData`/`fetchGeoChildren` live under `memberClient` with their own `_decodeEnvelope` (F-06) because the member API mixes envelope-shaped bodies with ASP.NET problem+json.
- `Failure` (from the envelope / Dio / problem+json) carries the server's own message through `Failure.fromEnvelope`, `Failure.problemMessage`, `Failure.fromDio` (`core/resources/failure.dart`).

## Auth interceptors

`core/network/auth_interceptor.dart` + `auth_challenge_retry_interceptor.dart` + `session_renewer.dart`:

- `AuthChallengeRetryInterceptor` exists *because* `validateStatus: true` means a rejected token comes back as a normal status-401 `Response`, never an error — so a plain `onError` interceptor would never see it.
- Both interceptors guard loops with `extra['_retried']` and serialise renewals through a shared future so a burst of 401s triggers one login, not N.
- `callApi` pre-checks `session.needsRenewal` and renews before sending (margin = `ApiConfig.tokenRefreshMargin`).

## Flexible JSON + redaction

- `core/network/lenient_json.dart` — `LenientInt` / `LenientDouble`: the live API mixes `"4899"` vs `4899` on the same field, `role_id: "22,31"`; unparseable values become null rather than failing a whole sync. Applied via `@JsonSerializable` converters on the export/login models.
- `redactLogLine` scrubs Authorization headers / token payloads from `_dio` logs (`core/di/network_module.dart`). No no-verify badge; HTTPS is the rule.
- `ApiConfig.host` is committed as the LAN address `192.168.0.68` with production `upakul.coastbd.net` commented above it — **check before running anything** against a server (see AGENTS.md).

## Tests

- `core/network/network_module_test.dart` (three clients, ports, redaction), `auth_interceptor_test.dart`, `auth_challenge_retry_interceptor_test.dart`, `api_call_test.dart` (envelope over HTTP-status rule), `lenient_json_test.dart`.

## Vendor dependencies

- Blocker 1b — `BulkProcess/Export` returns `registers: null` for the Credit/Development Officer role (top blocker; see F-03).
- Blocker 9 — canonical token contract / refresh-endpoint question (see F-01).