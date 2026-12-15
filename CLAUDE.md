# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

An offline-first Android app in Flutter for COAST Foundation's microfinance field officers, built against COAST's existing production backend. Officers download their registers, collect from members with no connection, and the queue uploads when signal returns.

The Flutter project is the repo root — every command below runs from here. `docs/` holds the feature briefs and the client contract; the Postman collection and the proposal live outside the repo in `../management-docs/`.

Milestones 1 and 2 (auth, sync, collection, member entry, loan proposal) are complete client-side; auth, register sync and member entry are integrated end-to-end against the live server, collection upload is coded against deployed-but-never-exercised routes, and loan proposal has no endpoint. Milestones 3 and 4 (approvals, location) are **blocked on the vendor** and exist only as routed stubs.

Every claim about what the server does is verified and dated in [docs/out/COAST_MFI_API_Blockers.md](docs/out/COAST_MFI_API_Blockers.md) and [docs/out/COAST_MFI_API_Reference.md](docs/out/COAST_MFI_API_Reference.md). Read those before concluding something is an app bug — several things that look like one are not.

## Commands

```bash
flutter pub get
dart run build_runner build             # drift, freezed, json_serializable, injectable
flutter test                            # 46 files, 428 tests
flutter test test/core/utils/app_date_test.dart          # one file
flutter test --plain-name "due can be negative"          # one test by name
flutter analyze
flutter gen-l10n                        # after editing lib/config/l10n/*.arb
flutter build apk --debug
```

**Build switches live in `.env`** (gitignored; `cp .env.example .env` once). They are compile-time `bool.fromEnvironment` values, so they are passed with `--dart-define-from-file`, not read at runtime — `demoMode` and the upload binding must be constants. A `--dart-define` on the command line overrides the same key in the file. Android Studio has shared run configurations in `.run/` (`main (.env)`, `main (demo)`); VS Code has the same two in `.vscode/launch.json`. Never put a secret in `.env`: everything in it is compiled into the APK.

```bash
flutter run --dart-define-from-file=.env
```

**Run codegen after touching** any Drift table, freezed class, `@JsonSerializable`, or injectable registration. A DI change that isn't regenerated fails at `injection.config.dart`, not at the file you edited.

**Every build, debug included, uploads collections to the real server** (`MOCK_UPLOAD` defaults to false — Riadul's decision, 06 Oct 2026). The vendor has supplied no test environment, so against COAST's host **a sync writes real records for real members**. Read the `[UPLOAD]` log to see what was sent and what the server answered. The local mock, which sends nothing, is an explicit opt-in:

```bash
flutter run --dart-define-from-file=.env --dart-define=MOCK_UPLOAD=true
```

**Upload log.** In debug builds every collection upload writes an `[UPLOAD]` trace: which adapter ran (MOCK means nothing reached the server), the exact request body, the server's full response (the network logger omits response bodies), and what happened to each queued entry. Read it in the `flutter run` console or with `adb logcat | grep UPLOAD`. `core/utils/upload_log.dart`; never in release.

**Demo mode runs the whole app with no server.** For testing while the vendor's host is down, or without touching production:

```bash
flutter run --dart-define-from-file=.env --dart-define=DEMO_DATA=true   # or DEMO_DATA=true in .env
```

`DemoInterceptor` (`core/demo/`) sits last on all three Dio clients and answers every request on the device from `DemoBackend` — sign-in, register download, member entry, collection upload — in the server's real shapes. Unknown routes get a local 404; nothing reaches the network. Data is `assets/demo/demo_data.json.gz`, built by `python3 tool/build_demo_data.py` from the 07 Sep 2026 capture with **fake identities** and added DPS / loan targets / realizable amounts. Scenarios: any user id signs in; user id `7700` or `6613` (the real CDO ids) gets `null` registers; password `wrong` gets the 404; a member named with "duplicate" is refused. Airplane mode still fails requests as offline. Never on in a release build. A "DEMO" ribbon shows on every screen.

**`ApiConfig.host` is production** (`upakul.coastbd.net`, HTTPS) — there is no staging host, so every write from a debug run is real. A developer's LAN backend (`192.168.0.68`, plain HTTP) is commented out beside it; switching to it needs both the `http` scheme in the base URLs *and* `usesCleartextTraffic` in the debug manifest, since COAST does not answer plain HTTP and Android blocks cleartext. Do not "fix" a connection failure by dropping the `s`.

## Architecture

Clean architecture per feature — `data/` → `domain/` → `presentation/` — with `core/` and `config/` shared. Stack: BLoC/Cubit, Drift (SQLite), Dio, go_router, get_it + injectable, freezed, fpdart.

Decisions worth knowing before navigating:

**Three Dio clients, not one.** Registered as `@Named(ApiConfig.authClient)` / `@Named(ApiConfig.dataClient)` / `@Named(ApiConfig.memberClient)` so a call site cannot pick wrong. Auth (port 800) and data (port 802) are strictly separated — neither serves the other's routes, and hitting the wrong one 404s exactly like a missing endpoint. The member client shares port 800 with auth but is a separate instance because it *consumes* a token where login *mints* one: it carries `AuthInterceptor`, which on the auth client would be circular.

**There are two tokens, and sending the wrong one fails in a way that reads as a bug elsewhere.** `account/login` returns a raw token; `account/RefreshTokenWithModuleMenu` exchanges it for a module-scoped JWT carrying `Moduleid` / `Moduleroleroleid` claims. They are validated with **different signing keys**:

| Client | Bearer | Wrong one gives |
| --- | --- | --- |
| data (802) | `StoredSession.rawToken` | 401 "The signature key was not found" |
| member (800) | `StoredSession.token` (module-scoped) | 401, same message |

That is what the `dataClient: true` flag on `AuthInterceptor` and `AuthChallengeRetryInterceptor` selects. Never collapse the two fields into one.

**Two interceptors handle auth, and the second exists because of `validateStatus`.** `AuthInterceptor` attaches the bearer, renews proactively before the 3h20m expiry, and recovers a thrown `DioException`. But every client sets `validateStatus: (_) => true`, so a rejected token arrives as an ordinary `Response` with status 401 — never reaching `onError`. `AuthChallengeRetryInterceptor` catches that in `onResponse`, re-logs-in once, and replays. Both guard against loops with `extra['_retried']` and serialise concurrent renewals through a shared future — a sync issues one request per register, and without the lock each would start its own login.

**Navigation is a `StatefulShellRoute.indexedStack`.** Three bottom tabs (Home, Collection, Sync), each with its own navigator, so a tab keeps its stack and scroll position. Member entry, loan proposal and the two stubs are pushed on the **root** navigator via `parentNavigatorKey: _rootKey`, so they cover the bottom bar. Adding a screen means choosing which of those two it is.

**Some features are thinner than the layout suggests.** `features/` holds only authentication, collection, dashboard, loan_proposal, member_entry and sync; dashboard and loan_proposal have no `data/` or `domain/` at all. There is no `features/approvals` or `features/location` — those two stubs are screens declared inline in `config/router/router.dart`. The sync engine lives in `features/sync/domain/usecases/`, not under `core/`.

**Feature visibility is gated by `ModuleAccess`** (`features/authentication/domain/entities/module_access.dart`). The login response lists *web* back-office modules, not mobile screens, so `MobileFeature` maps them onto what this app implements — currently every feature keys off holding the Micro Finance (`mf`) module. The per-feature switch looks redundant and is not: `role_id` is the only permission signal the server sends, with no Add/Edit/approve granularity, so when the vendor supplies it only that method changes. Drawer entries and dashboard tiles both call `access.can(...)`.

## The API will surprise you

Every item here came from the live server behaving unexpectedly, cost real debugging, and is covered by a test. Do not "simplify" any of them.

**HTTP status is not trustworthy.** A wrong password returns **404** with the real code in the body. All requests go through `callApi()` in `core/network/api_call.dart`, which decides success from the envelope's `statusCode`. Every Dio client sets `validateStatus: (_) => true` deliberately — throwing on non-2xx would discard the only place the real reason lives. The member endpoints are the exception that proves it: they can answer with ASP.NET `problem+json` instead of an envelope, which `MemberRemoteDataSource._decodeEnvelope` unpacks specifically so validation errors surface as the server's own wording.

**The server mixes JSON types on the same field.** `personal.userId` is the string `"4899"` while `employeeId` beside it is a number. `role_id` is `"22,31"` — a *list* hiding in a scalar field. One group sends coordinates as quoted strings while 69 send null. Everything numeric decodes through `core/network/lenient_json.dart`. The first of these blocked sign-in entirely; the second silently dropped a module's roles.

**Register ids are non-contiguous and names do not encode them.** The live account returns `1, 2, 3, 4, 7`, and `registerId: 7` is named "Reg-05". Never iterate `1..n` or derive one from the other. Sync only requests ids the server just listed.

**An unknown `registerId` returns 200 with empty collections**, indistinguishable from an empty branch. An empty result therefore never overwrites local data — it is reported as `RegisterSyncOutcome.empty`.

**No delta sync exists.** `BulkProcess/Export` takes only `registerId` — no `since`, no ETag — so every pull transfers the full ~664 KB per register. Per-register refresh is the only lever; the rest is requested from the vendor.

**The register list returns `null` for the Credit and Development Officer role** — the exact role this app is built for — while a Branch Accountant at the same branch lists five. This is the top outstanding vendor blocker, not an app bug: an officer signs in fine and has nothing to collect against. `pull_sync_usecase` handles it as a genuine empty state rather than an error, so do not "fix" it in the client.

**The write side is half-built, and each half is blocked differently.** Check the state before assuming:

| Write | Endpoint | State |
| --- | --- | --- |
| Collection | `collection/bulk`, `collection/single` | Deployed 18 Sep 2026. **First real POSTs 06 Oct 2026:** the spec's `MM/dd/yyyy` date and decimal amounts were refused (400); the app now sends ISO 8601 and whole-taka integers, and the request binds. It is then refused **406 "Transaction date not match."** — the login token port 802 accepts has an empty `TransactionDate` claim, and 802 rejects the module token that has one. **Vendor blocker; no collection can upload until they fix it.** |
| Member entry | `member/checker` → `member/Create` | Live and integrated. |
| Loan proposal | none | No endpoint at all. |

Collections go through `UploadPort` (`features/collection/domain/upload_port.dart`); the field names in `CollectionPayload.toJson()` are still transcribed from the written spec, not verified, so keep them in that one place. `HttpUploadPort` treats a success as the whole batch landing — the real response is **per item** (`[{memberId, Message, statuscode}]`, three casing conventions in one object, and that `statuscode` is *not* the envelope's `statusCode`), so reading partial success is the next change there and the return type already allows it.

**The member endpoints take multipart FormData with PascalCase field names, not JSON.** As JSON the server refuses every field as "required"; as FormData against its `[FromForm]` DTO it binds. That single discovery is what made member entry work, and the camelCase→PascalCase map at the top of `MemberRemoteDataSource` is the record of it. Nulls are omitted entirely, booleans ride as the strings `true`/`false`, and the four image fields attach as files.

**Member entry falls back to the outbox only on a *retryable* failure.** Offline or a missing route queues the member locally; a server *rejection* (duplicate member, invalid input) keeps the form open with the server's wording. Queueing a rejected member would hide a permanent error behind a sync that can never succeed — and a queued duplicate fails on every drain, blocking the queue behind it. That decision, the checker-then-create order, the form rules and the wire payload all live in `features/member_entry/domain/` (`SubmitMemberUsecase`, `member_validation.dart`, `MemberEntryPayload`), not in the screen, and are tested there without pumping a widget. Enumerated fields (gender, marital status) carry their API code with the value — never derive a code from a localised label.

## Invariants — do not refactor these away

**Saving a collection never touches the network.** `CollectionDao.saveCollection` writes the outbox entry and the daily-sheet record in one Drift transaction and returns. The figure represents cash an officer is physically holding; the save must not be able to fail for connectivity reasons.

**Every date goes through `AppDate`.** Formats — display `dd MMM yyyy`, collection request ISO 8601 at midnight (`2026-08-03T00:00:00`; the spec's `MM/dd/yyyy` was refused by the server on 06 Oct 2026), member API `dd-MMM-yyyy`, ISO 8601 inbound. Both formatters are pinned to `en_US`, which matters twice: under `bn` they would emit Bangla digits onto the wire, and `en_US` is the only locale `intl` bundles, so formatting cannot throw before `initializeDateFormatting` runs. Never construct a `DateFormat` elsewhere.

**Amounts and dates stay in Latin digits in both languages**, to match the paper register and COAST's web system. Localise the labels around them, not the figures.

**A re-sync must never disturb recorded work.** `replaceRegisterData` deletes and reinserts server-owned tables only; `collection_records` and `outbox_entries` are untouched. Amounts are serialised at save time so a changed server due cannot alter a queued payload.

**One outbox carries all three submission types.** `outbox_entries` is shared by collections, member entries and loan proposals, discriminated by `OutboxType`. Collections are written by `CollectionDao`, the other two by `SubmissionDao` — both into the same table, so anything touching ordering, retry or pending counts must account for entries it was not written for. `test/features/submissions_test.dart` covers the non-collection types.

**Outbox ordering needs the `id` tiebreaker.** Drift stores `DateTime` as whole seconds, so collections saved in the same second tie on timestamp. FIFO is a design requirement — ordering by `createdAt` alone is a bug.

**Fixed-height layouts containing text break in the field.** Officers run large Android font scales and Bangla is wordier. If a layout has a fixed height, its test must supply real device insets via `tester.view.padding` — a test that omits them passes while the device overflows. This has happened three times; `test/features/dashboard/dashboard_header_test.dart` documents the shape.

## Tests

46 files, 428 tests. The valuable ones parse **real captured payloads** in `test/fixtures/` rather than hand-written stubs, so a vendor contract change fails a test instead of the app in the field. When adding API handling, capture a real response and assert against it.

`test/features/collection/offline_loop_test.dart` is the one to read first — it covers the whole offline → queue → sync → confirm path including crash recovery and idempotency.

Keep the count in this file, `AGENTS.md` and `README.md` in step with `flutter test`; all three have gone stale before.

## Localisation

English and Bangla, 295 keys, zero untranslated. Add to **both** `lib/config/l10n/app_en.arb` and `app_bn.arb`, then `flutter gen-l10n`; `untranslated_bn.txt` should stay `{}`.

The Bengali font (Hind Siliguri) is **bundled in `assets/fonts/`**, not fetched. `google_fonts` downloads on first use, which in an offline-first app left a Bangla officer with no signal falling back to the device ROM's font. Do not reintroduce that dependency.

## Branding

COAST supplied the logo (`assets/images/logo.png`); the palette in `lib/config/theme/app_colors.dart` is sampled from it — red `#EF413A` (the sun), blue `#006CB7` (the waves).

**Blue is the primary, not red, and that is deliberate.** Red at this saturation is nearly the error colour, and this app uses red to mean an upload failed or a register was never synced. Making the brand red primary would leave an officer unable to tell chrome from a problem. `test/config/theme/branding_test.dart` asserts the two stay apart.

The mark is 563×443 and its waves are the same blue as the primary, so on any branded surface use `AppLogo.onBrand` — it seats the logo on a light tile. `AppLogo.plain` is for white backgrounds. Nothing else should hard-code a colour.

## Documents

| | |
| --- | --- |
| [docs/feature/](docs/feature/README.md) | **Start here for any feature work** — a one-page brief per feature (F-01…F-09) plus the cross-cutting modules, each naming its key files, API surface and unbreakable rules |
| [docs/in/COAST_MFI_Implementation_Plan.md](docs/in/COAST_MFI_Implementation_Plan.md) | Design, app flow, build order |
| [docs/out/COAST_MFI_Progress_Report.md](docs/out/COAST_MFI_Progress_Report.md) | What is built, and what the live API actually does |
| [docs/out/COAST_MFI_API_Blockers.md](docs/out/COAST_MFI_API_Blockers.md) | Outstanding vendor requirements, with what each one blocks |
| [docs/out/COAST_MFI_API_Reference.md](docs/out/COAST_MFI_API_Reference.md) | Endpoint-by-endpoint record of what the server actually returns, with full bodies |
| [../management-docs/COAST_MFI_API.postman_collection.json](../management-docs/COAST_MFI_API.postman_collection.json) (outside the repo) | API contract, with per-request verification notes and dates |

When a document and the live server disagree, the server wins — and the Postman collection's descriptions record what was actually verified, and when. Preserve that convention when updating them.
