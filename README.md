# COAST MFI — Field Collection App

An Android app for COAST Foundation's microfinance field officers. Officers download their registers, collect from members offline, and the queue uploads when a signal returns.

Built in Flutter against COAST's existing production backend. See [docs/in/COAST_MFI_Implementation_Plan.md](docs/in/COAST_MFI_Implementation_Plan.md) for the full design and [docs/COAST_MFI_Proposal.pdf](../management-docs/COAST_MFI_Proposal.pdf) for the contracted scope.

---

## Status

| Milestone | Scope | State |
| --- | --- | --- |
| **1** | Foundation, auth, member entry, loan proposal | Complete client-side — **no submit endpoint** |
| **2** | Offline mode, collection, sync | Complete client-side — **upload route 404s** |
| **3** | Notifications, approval workflows | **Blocked** — no endpoints, no permission model |
| **4** | Location tracking | **Blocked** — no coordinate data |

428 tests, `flutter analyze` clean, builds a signed-capable debug APK.

Milestones 3 and 4 are routed and reachable in the app, but show an explicit "awaiting API" state rather than fabricated data. Everything blocking them is written up in **[docs/out/COAST_MFI_API_Blockers.md](docs/out/COAST_MFI_API_Blockers.md)** — send that to the vendor.

---

## Getting started

Requires Flutter 3.41+ / Dart 3.11+.

```bash
flutter pub get
dart run build_runner build        # drift, freezed, json_serializable, injectable
cp .env.example .env               # once — local build switches, gitignored
flutter run --dart-define-from-file=.env
```

`.env` holds the build switches (`DEMO_DATA`, `MOCK_UPLOAD`), documented in `.env.example`. Android Studio and VS Code have ready-made run configurations — **main (.env)** and **main (demo)** — in `.run/` and `.vscode/launch.json`.

**Demo mode** runs the whole app against bundled dummy data with no server — safe to save, sync and create members:

```bash
flutter run --dart-define-from-file=.env --dart-define=DEMO_DATA=true
```

Any user id signs in; user id `7700` or `6613` shows the no-registers case; password `wrong` shows the wrong-password error.

Everything else:

```bash
flutter test                       # 428 tests
flutter analyze
flutter gen-l10n                   # after editing lib/config/l10n/*.arb
flutter build apk --debug
```

**Every build, debug included, uploads collections to COAST's real server** — there is no test server, so a sync from a debug build writes real records on production. To use the local mock instead, which sends nothing:

```bash
flutter run --dart-define-from-file=.env --dart-define=MOCK_UPLOAD=true   # local mock: sends nothing
```

---

## Architecture

Clean architecture per feature, with `core` and `config` shared.

```
lib/
├── config/      theme, routing, localisations (en + bn)
├── core/        network, Drift database, shared widgets, services
└── features/    authentication · sync · collection · member_entry
                 loan_proposal · dashboard · approvals* · location*
                                              (* stubs — see Status)
```

**Stack:** BLoC/Cubit · Drift (SQLite) · Dio · go_router · get_it + injectable · freezed · fpdart.

Each feature keeps `data/` → `domain/` → `presentation/`. Navigation is a `StatefulShellRoute.indexedStack`, so each bottom-nav tab keeps its own stack and scroll position — an officer part-way down a daily sheet can check Sync and come back to the same place.

---

## What you need to know before changing anything

These are not style preferences. Each one came from the live API behaving unexpectedly, and each is covered by a test.

**Dates go through `AppDate` — always.** Three formats are in play: display `dd MMM yyyy`, request ISO 8601 (`2026-08-03T00:00:00` — the spec's `MM/dd/yyyy` was refused by the server on 06 Oct 2026), and ISO 8601 from the server. Both formatters are pinned to `en_US`, which is deliberate twice over: under `bn` they would emit Bangla digits onto the wire, and `en_US` is the one locale `intl` bundles, so formatting cannot throw before initialisation completes.

**HTTP status is not trustworthy.** A wrong password returns **404** with the real code in the body. Everything goes through `callApi()`, which reads the envelope's `statusCode`. Never branch on the transport code.

**The server mixes JSON types on the same field.** `personal.userId` is the string `"4899"` while `employeeId` beside it is a number; `role_id` is `"22,31"` — a *list* in a scalar field; one group sends coordinates as quoted strings. All numeric fields decode through the converters in `core/network/lenient_json.dart`. This once blocked sign-in entirely.

**Register ids are non-contiguous and names don't encode them.** The live account returns `1, 2, 3, 4, 7`, and `registerId: 7` is named "Reg-05". Sync only ever requests ids the server just listed. An unknown id returns 200 with empty collections, so an empty result never overwrites good local data.

**Saving a collection never touches the network.** It writes the outbox entry and the daily-sheet record in one Drift transaction and returns. That figure represents cash an officer is physically holding, so the save must not be able to fail for connectivity reasons.

**Fixed-height layouts containing text break in the field.** Officers run large Android font scales and Bangla is wordier than English. Where a header has a fixed height, its test must supply real device insets — see `test/features/dashboard/dashboard_header_test.dart` for the shape of that bug and its cover.

---

## Tests

17 test files. The valuable ones parse **real captured API payloads** (`test/fixtures/`) rather than hand-written stubs, so a contract change fails a test instead of the app in the field.

| Area | Covers |
| --- | --- |
| `core/utils/app_date_test` | the three date formats, locale independence |
| `features/sync/export_models_test` | the live 664 KB export, including its oddities |
| `features/sync/pull_sync_usecase_test` | id validation, empty-result and partial-failure guards |
| `features/collection/offline_loop_test` | offline → queue → sync → confirm, crash recovery, FIFO |
| `features/sync/resync_preserves_work_test` | a re-sync never disturbs recorded cash |
| `config/theme/bangla_typography_test` | the bundled font renders the app's own Bangla strings |

---

## Localisation

English and Bangla, 186 keys, zero untranslated. Switchable from the login screen and the drawer.

The Bengali font (**Hind Siliguri**) is **bundled**, not fetched. `google_fonts` downloads on first use, which in an offline-first app left a Bangla officer with no signal falling back to whatever the device ROM shipped.

Amounts and dates stay in Latin digits in both languages so they match the paper register and COAST's web system.

---

## Configuration

| | |
| --- | --- |
| Auth API | `https://upakul.coastbd.net:800/api/v1/` |
| Data API | `https://upakul.coastbd.net:802/api/v1/` |
| App id | `net.coastbd.coast_mfi` |
| minSdk / targetSdk | 24 / 36 |

The two ports are **strictly separated** — neither serves the other's routes, and a request to the wrong one 404s exactly like a missing endpoint. They are bound to two separate Dio clients so a call site cannot get it wrong.

No staging host has been provided; all verification to date has run against live production.

**Branding** uses COAST's supplied logo (`assets/images/logo.png`). The palette in `lib/config/theme/app_colors.dart` is sampled from it — red `#EF413A`, blue `#006CB7`. Blue leads the interface: red at that saturation is indistinguishable from the app's error colour, and red already means "upload failed" here. No formal brand sheet has been issued, so those two values are what to check if one arrives.

---

## Documents

| | |
| --- | --- |
| [docs/in/COAST_MFI_Implementation_Plan.md](docs/in/COAST_MFI_Implementation_Plan.md) | Design, app flow, build order |
| [docs/out/COAST_MFI_Progress_Report.md](docs/out/COAST_MFI_Progress_Report.md) | What is built, and what the live API actually does |
| [docs/out/COAST_MFI_API_Blockers.md](docs/out/COAST_MFI_API_Blockers.md) | Outstanding vendor requirements — **send this** |
| [docs/COAST_MFI_API.postman_collection.json](../management-docs/COAST_MFI_API.postman_collection.json) | API contract, with per-request verification notes |
| [CLAUDE.md](CLAUDE.md) | Repository guidance for AI coding assistants |
