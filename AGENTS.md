# AGENTS.md

Offline-first Android app in Flutter for COAST Foundation microfinance field officers, built against COAST's live production backend. This file sits in the Flutter project, which is where every command below is run from. Longer-form context lives in [CLAUDE.md](CLAUDE.md) and `docs/`; this file is the part that changes how you work.

The current test counts and API state below are **verified by running the suite**: **46 files / 428 tests / 295 l10n keys**, and **three** Dio clients. `CLAUDE.md` and `README.md` agree; `docs/out/*.md` may still carry older counts.

## Commands

```bash
flutter pub get
dart run build_runner build             # drift, freezed, json_serializable, injectable
flutter test                            # 46 files, 428 tests — all pass
flutter test test/core/utils/app_date_test.dart          # one file
flutter test --plain-name "due can be negative"          # one test
flutter analyze                         # must stay clean (this is the only lint gate; no CI)
flutter gen-l10n                        # after editing lib/config/l10n/*.arb (needs both app_en.arb + app_bn.arb)
flutter build apk --debug
```

- Run codegen after touching any Drift table, freezed class, `@JsonSerializable`, or injectable change. A DI change you forget to regenerate fails in `injection.config.dart`, not at the file you edited.
- **Every build, debug included, uploads collections to the real server** (`MOCK_UPLOAD` defaults to false in `core/di/injection.dart` since 06 Oct 2026). There is no test server: a debug sync writes real records on production. The local mock is an explicit opt-in: `MOCK_UPLOAD=true`. Build switches live in `.env` (gitignored; see `.env.example`) and are passed with `flutter run --dart-define-from-file=.env`. Demo mode: `DEMO_DATA=true` — no server at all.
- **Check `ApiConfig.host` before running anything against a server.** It is committed as the LAN address `192.168.0.68` over `http`, with production `upakul.coastbd.net` commented out one line above. Running against the LAN box silently does nothing useful and every URL in the docs looks wrong.

## Architecture — three Dio clients, not two

Registered as `@Named(ApiConfig.authClient|dataClient|memberClient)` in `core/di/network_module.dart`.

| Client | Port | Bearer | Interceptor |
| --- | --- | --- | --- |
| `authClient` | 800 | — (login mints the token) | none (would be circular) |
| `dataClient` | 802 | `StoredSession.rawToken` | `AuthInterceptor` + `AuthChallengeRetryInterceptor`, both `dataClient: true` |
| `memberClient` | 800 | `StoredSession.token` (module-scoped) | both interceptors, `dataClient: false` |

The two tokens are validated with **different signing keys** — send the wrong one and you get 401 "The signature key was not found" in the body. Never collapse the fields.

- Every client sets `validateStatus: (_) => true`. All requests go through `callApi()` in `core/network/api_call.dart`, which decides success from the envelope's **`statusCode`, not the HTTP status** (a wrong password is HTTP 404). Never branch on transport status.
- `AuthChallengeRetryInterceptor` exists because `validateStatus: true` means a rejected token arrives as a normal `Response` (status 401), never an error. Both interceptors guard loops with `extra['_retried']` and serialise renewals through a shared future.
- The member endpoints take **multipart FormData with PascalCase field names** (`[FromForm]` DTO) — as JSON the server refuses every field. See the camel→Pascal map at the top of `MemberRemoteDataSource`. Nulls are omitted, booleans ride as `"true"`/`"false"`, images attach as files.

## The API does not behave

- Register ids are non-contiguous and names don't encode them (`registerId: 7` = "Reg-05"). Never iterate `1..n`.
- Unknown `registerId` → 200 with empty collections, indistinguishable from an empty branch. An empty result never overwrites local data.
- Numeric fields mix JSON types on the same field (`"4899"` vs `4899`, `role_id: "22,31"`); decode through `core/network/lenient_json.dart`.
- **Top outstanding blocker, not an app bug:** `BulkProcess/Export` returns `registers: null` for the Credit and Development Officer role — the exact role this app is for. Don't "fix" it in the client. (The add-register-by-id workaround lives on branch `feature/add-register-by-id`, not main.)
- No delta sync: every pull transfers the full ~664 KB per register.
- Collection upload routes now **exist** (deployed 18 Sep 2026) but **no successful POST has ever been made** — only host is production. The first real POST (06 Oct 2026) was refused for the date: the spec's `MM/dd/yyyy` is not readable as a `DateTime`, so the app now sends ISO 8601 (`2026-10-06T00:00:00`); nothing else is confirmed yet. Field names in `CollectionPayload.toJson()` are transcribed from the written spec — keep them in that one file. Real response is per item (`[{memberId, Message, statuscode}]`), and that `statuscode` is not the envelope's `statusCode`.
- Member entry (`member/checker` → `member/Create`) **is live and integrated**. Loan proposal has no endpoint at all.

## Invariants — do not refactor away

- **Saving a collection never touches the network.** `CollectionDao.saveCollection` writes outbox + daily-sheet in one Drift transaction and returns (that's cash in the officer's hand).
- Every date goes through `AppDate` — display `dd MMM yyyy`, request ISO 8601 (`2026-08-03T00:00:00`), ISO inbound — pinned to `en_US` (Bangla digits on the wire is a bug; `intl` only bundles en_US). Never construct a `DateFormat` elsewhere.
- A re-sync never disturbs recorded work: `replaceRegisterData` only touches server-owned tables; `collection_records` and `outbox_entries` are untouched.
- One outbox carries collections, members and loan proposals (`OutboxType`). FIFO ordering needs the `id` tiebreaker — Drift stores `DateTime` as whole seconds.
- Fixed-height layouts with text break in the field (large font scales, wordier Bangla). A fixed-height layout's test must supply real insets via `tester.view.padding` or it passes on the host and overflows on the device.

## Tests

Valuable ones parse **real captured payloads** in `test/fixtures/` (`login_response.json`, `export_registers.json`, `export_register_1.json`). When adding API handling, capture a real response and assert against it. `test/features/collection/offline_loop_test.dart` covers the whole offline → queue → sync → confirm path including crash recovery and idempotency — read it first.

## Localisation & branding

- English + Bangla, **263 keys each**, `untranslated_bn.txt` must stay `{}`. Add every key to both ARB files.
- The Bengali font (Hind Siliguri) is **bundled** in `assets/fonts/` — never reintroduce `google_fonts` (it downloads at first use; this app is offline-first).
- Blue `#006CB7` is the primary; red `#EF413A` means error/failed-upload and must never become chrome. On branded surfaces use `AppLogo.onBrand`. `test/config/theme/branding_test.dart` pins this.
- `flutter_secure_storage` is pinned to 10.x — v11 compiles against Android SDK 37, which the toolchain's AGP (8.11) cannot resolve. Don't bump it.

## Reading the docs

`docs/out/COAST_MFI_API_Reference.md` (what the server actually returns, verified 18 Sep 2026), `docs/out/COAST_MFI_API_Blockers.md` (outstanding vendor requirements), `../management-docs/COAST_MFI_API.postman_collection.json` (contract with per-request verification notes). When a document and the live server disagree, **the server wins**. Several things that look like app bugs are recorded vendor behaviour — read the docs before concluding one.

`lib/features/approvals/` and `lib/features/location/` are empty scaffold dirs (both are blocked on the vendor; stubs are screens in `config/router/router.dart`), as are `core/sync`, `core/constants`, `core/extensions`, `config/bloc`, `config/observers`. The sync engine lives in `features/sync/domain/usecases/`. Empty dirs here are scaffold, not missing files.