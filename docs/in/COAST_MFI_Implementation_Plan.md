# COAST MFI Mobile App — Flutter Project Plan

## Context

COAST Foundation needs a native Android app for MFI field officers: member registration, loan proposals, daily collections, approvals, and location tracking, all working offline in rural Bangladesh. The backend already exists in production. The contract is [COAST_MFI_Proposal.pdf](../COAST_MFI_Proposal.pdf) — BDT 80,000, 7 weeks, 4 milestones, Android only.

`/Users/riadul/Development/COAST_FOUNDATION` currently holds only `docs/`. This plan scaffolds the Flutter project and builds it out.

**The dominant constraint is that most of the API does not exist yet.** Verified against live on 07 Sep 2026: login and both export calls return 200. Everything else — all three `/collection` upload routes — returns 404, and Member Entry, Loan Proposal, approvals and location have no endpoints in the collection at all. So the plan builds the two verified reads to production quality, captures everything else offline into a durable outbox, and puts every write behind one swappable port. When the vendor supplies real routes, the adapter changes and nothing else does.

Decisions taken with the user: **Drift** for local storage, **adapter + local mock server** for blocked writes, **English + Bangla switchable**, **depth-first on Milestones 1–2 with M3/M4 stubbed**.

## Design

### Who this is for

A field officer walks a route, visits 20–70 members a day, and records cash against a paper register. One hand holds the phone, the other holds cash. The device is low-end, the screen is in sunlight, and the network is unreliable. Every design choice below follows from that.

1. **Offline is the normal state, not an error.** No blocking "no internet" dialogs, ever. A persistent status chip in the app bar: green *Synced* · amber *N pending* · grey *Offline*. Tapping it opens the sync screen.
2. **The working date is global and always visible.** The web system has a "Set Date" concept and collections are stamped with it, not with the device clock. A wrong date silently corrupts a day of collections, so it lives in the app bar on every screen and is confirmed on login.
3. **Minimise typing.** Amount fields open a numeric keypad pre-filled with the due amount — the common case (paid in full) is one tap. Quick-fill chips for Full / Half / Custom.
4. **Search must feel instant over 1543 members.** Debounced query against indexed Drift columns (name, code, phone) in a bottom sheet — never an in-memory filter over a loaded list.
5. **Money is never ambiguous.** One `MoneyText` widget: ৳ prefix, thousands separators, tabular figures, right-aligned. Due / paid / remaining always visually distinct.
6. **Long forms never lose work.** Member Entry (4 tabs) and Loan Proposal are steppers with per-step validation and continuous draft autosave to Drift.
7. **Thumb-reachable, sunlight-readable.** 48dp minimum targets, primary actions in the bottom third, no thin grey text on critical numbers.

### Visual system

Material 3, seeded colour scheme, light theme committed (dark deferred — field use is daytime and the proposal doesn't budget it).

**COAST's brand colours and logo were never delivered** (proposal Section 9, prerequisites 3). Build against a documented placeholder palette confined to `lib/config/theme/app_colors.dart` so rebranding is a one-file change. Use a deep teal primary — financial, trustworthy, and distinct from the generic Material blue.

Follow the existing house theme idiom from `~/Development/BFSL/astute-app/lib/config/theme/theme.dart`: a `buildAppTheme({required bool isBangla})` returning themed `InputDecorationTheme` / `AppBarTheme`, with `GoogleFonts.anekBanglaTextTheme()` applied **only** for the `bn` locale (its Latin glyphs are worse than the platform default).

## App flow

### Navigation graph

```mermaid
flowchart TD
    Splash[Splash] --> Tok{Valid token?}
    Tok -- no --> Login[Login]
    Tok -- yes --> Date{Working date set<br/>for today?}
    Login --> First{First run?}
    First -- yes --> Initial[Initial sync<br/>registers then per-register]
    First -- no --> Date
    Initial --> Date
    Date -- no --> Picker[Set working date]
    Date -- yes --> Dash[Dashboard]
    Picker --> Dash

    Dash --> Coll[Collection]
    Dash --> ME[Member Entry]
    Dash --> LP[Loan Proposal]
    Dash --> Sync[Sync centre]
    Dash --> Appr[Approvals · stub]
    Dash --> Map[Map · stub]
    Dash --> Prof[Profile]

    Coll --> Reg[Register] --> Grp[Group list] --> Mem[Daily sheet] --> Entry[Collection entry]
    Entry --> Outbox[(Outbox)]
    ME --> Outbox
    LP --> Outbox
    Outbox --> Sync
```

### The daily loop

This is the path a field officer walks 20–70 times a day, and the one to optimise hardest:

1. **Dashboard** — working date and sync status pinned in the app bar. Today's progress: *48 of 132 collected · ৳ 24,300*.
2. **Register** — skipped automatically when the officer has only one; the observed account has 5.
3. **Group list** — each row shows collected/total and a progress bar, so the next group to visit is obvious.
4. **Daily sheet** — members of that group, each showing name, code, total due, and a state chip: *Pending · Collected · Queued*. Search sits at the top for out-of-order visits.
5. **Collection entry** (bottom sheet, not a new page — the officer stays in context): compulsory savings, voluntary savings, one row per outstanding loan showing due/target/realizable with amount + rebate, then DPS/FDR rows. Every amount field is pre-filled with the due amount and opens a numeric keypad; Full / Half / Custom chips cover the rest. A running total sits above the Save button.
6. **Save** — writes one `outbox_entries` row plus a local "collected on `workingDate`" marker in a single Drift transaction, then returns to the sheet with the row now *Queued* and group progress advanced. **No network call happens here.** Save must never be able to fail for connectivity reasons.
7. **Sync** — automatic on reconnect, or manual from the status chip.

### Sync centre

One screen, two halves. **Pull**: per-register rows with `lastSyncedAt` and progress during a run. **Push**: pending / failed counts, a retry action, and an inspectable list of failed entries with their last error — a field officer needs to be able to tell a supervisor *which* entries didn't go, and nothing may be silently dropped.

### Form flows

**Member Entry** — a 4-tab stepper (General Setup → Address → Others Info → Identifier) with per-step validation, cascade location selects, GPS capture, and image upload. Draft autosaves to Drift on every field change, so the form survives a kill or a battery death.

**Loan Proposal** — cascade Group → Member, which then populates member info, savings summary and existing loans **from local data** (no network round trip); then Component → Purpose → proposed amount validated against the min/max band the web screen shows, employment counts, two optional guarantors, and images. Review step before queueing.

Both end at the outbox, not at an HTTP call — neither has a submit endpoint yet.

### Session and connectivity behaviour

Token expiry at 3h20m is shorter than a working day, so `AuthInterceptor` re-authenticates silently in the background; the officer sees nothing. Only if re-login fails does the app return to Login — and **the outbox survives logout**, because queued collections are the officer's cash record and must never be lost to an auth event. Connectivity changes only ever move the status chip and start a background drain; they never interrupt, block, or dialog.

### Screen inventory

| Screen | Route | Milestone |
| --- | --- | --- |
| Splash · Login · Profile | `splash` `login` `profile` | M1 |
| Dashboard · Set working date | `dashboard` `setDate` | M1 |
| Member Entry (4-tab) | `memberEntry` | M1 |
| Loan Proposal | `loanProposal` | M1 |
| Register · Group list · Daily sheet · Collection entry | `collection*` | M2 |
| Sync centre | `sync` | M2 |
| Approvals list / detail · Notifications | `approvals*` | M3 — stub |
| Map · Check-in/out · Location history | `location*` | M4 — stub |

## Project structure

Mirrors the established house architecture in `astute-app` — clean architecture per feature, `core` / `config` / `features`, get_it + injectable, retrofit + dio, freezed, fpdart `Either<Failure, T>`, cubits, go_router.

```
COAST_FOUNDATION/coast_mfi/
├── lib/
│   ├── main.dart · app.dart
│   ├── config/
│   │   ├── bloc/app_bloc.dart            # session + global working date
│   │   ├── l10n/{app_en.arb, app_bn.arb}
│   │   ├── router/{router.dart, app_routes.dart}
│   │   └── theme/{theme.dart, app_colors.dart}
│   ├── core/
│   │   ├── di/injection.dart
│   │   ├── network/
│   │   │   ├── dio_factory.dart          # two named Dios — :800 and :802
│   │   │   ├── auth_interceptor.dart
│   │   │   └── api_envelope.dart         # {statusCode, message, data}
│   │   ├── database/{database.dart, tables/, daos/}
│   │   ├── sync/{sync_engine.dart, outbox_dao.dart, upload_port.dart}
│   │   ├── resources/{data_state, failure, usecase, entity}
│   │   ├── utils/app_date.dart           # ← the date module
│   │   ├── services/connectivity_service.dart
│   │   └── widgets/                      # AppTextField, AppButton, SearchableSheet,
│   │                                     # AmountField, MoneyText, SyncStatusChip
│   └── features/
│       ├── authentication/ · dashboard/ · sync/
│       ├── collection/ · member_entry/ · loan_proposal/
│       └── approvals/ · location/        # M3/M4 stubs
└── tool/mock_server.dart                 # stands in for the 404'd upload routes
```

Each feature keeps the house layering: `data/{data_sources/remote, models, repositories}` · `domain/{entities, repositories, usecases}` · `presentation/{cubit, screens, widgets}`.

## Key modules

### `core/utils/app_date.dart` — three formats, one module

Three formats are in play and mixing them is the single easiest way to corrupt data. All conversion goes through this file; nothing else may construct a `DateFormat`.

| Purpose | Format | Example |
| --- | --- | --- |
| Display | `dd MMM yyyy` | `03 Aug 2026` |
| Request | `MM/dd/yyyy` | `08/03/2026` |
| Export responses | ISO 8601 | `2026-06-10T00:00:00` |

```dart
static String display(DateTime d)  // DateFormat('dd MMM yyyy', 'en')
static String request(DateTime d)  // DateFormat('MM/dd/yyyy', 'en')
static DateTime parseApi(String s) // ISO 8601 from export
```

Both formatters are **pinned to the `en` locale**. Under the `bn` locale `DateFormat` would otherwise emit Bangla month names and Bangla digits — which would break `MM/dd/yyyy` on the wire and make displayed dates stop matching the vendor's web system. Store dates in Drift as UTC epoch, never as a formatted string.

### `core/network` — two ports, and HTTP status you cannot trust

Ports 800 and 802 are strictly separated; neither serves the other's routes. Register two Dio instances via injectable `@Named('auth')` / `@Named('data')`, backing two retrofit clients:

- `AuthApi` → `https://upakul.coastbd.net:800/api/v1/`
- `BulkApi` → `https://upakul.coastbd.net:802/api/v1/`

**Branch on the envelope's `statusCode`, never on the HTTP code** — wrong credentials come back as HTTP 404 with `{statusCode: 404, message: "Wrong password."}`. A generic `ApiEnvelope<T>` decodes `{statusCode, message, data}` and exposes `isSuccess`; repositories map it to `Either<Failure, T>` exactly as `astute-app`'s repo impls do.

`AuthInterceptor` injects `Authorization: Bearer <token>` (a raw `Token:` header returns 401), records token issue time, and re-authenticates ahead of the **3h20m** expiry — a field officer's shift outlasts one token. Store the token in `flutter_secure_storage`.

Never disable certificate validation. The chain is valid; if an old device rejects it, that device's trust store is stale — test on the oldest supported handset rather than working around it.

Login also returns a second JWT `authToken` with an identical payload and a different `jti`. Use `data.token` only, and log the discrepancy for the vendor.

### `core/database` — Drift schema

Tables: `registers`, `groups`, `members`, `member_loans`, `member_savings`, `term_savings`, `components`, `purposes`, `report_rows`, plus `outbox_entries` and `drafts`.

Indexes on `members(name, code, phone)` for search and on `members(groupId)`, `groups(registerId)` for the collection sheet joins. Sizing to design against: 5 registers, 70 groups, 1543 members, 1271 loans, 20383 report rows, ~664 KB and ~2s per register.

`outbox_entries`: `id, type (collection|memberEntry|loanProposal), payloadJson, status (pending|inFlight|failed|synced), attempts, lastError, createdAt, workingDate, idempotencyKey`.

**First task in this module is to capture a real export to `test/fixtures/export_register_1.json` and generate the models from it.** The Postman collection documents the containers (`generalSaving`, `loans[]`, `termSavings[]`, `reports[]`) but not every member-level field name.

### `core/sync` — pull, then push

**Pull.** Call `Export` with no params first — it returns *only* `registers[]`, everything else null. It is a discovery call, not an unfiltered export. Then call `Export?registerId=N` once per returned id. Two traps confirmed against live data:

- Register ids are **not contiguous** (observed 1, 2, 3, 4, 7). Never iterate `1..n`.
- An unknown id returns **200 with empty groups/members**, indistinguishable from an empty branch. Validate every id against the register list before requesting, and surface an empty result as a warning rather than silently showing nothing.

Write each register's payload in one Drift transaction with a per-register `lastSyncedAt`.

**Push.** `UploadPort` is the seam:

```dart
abstract interface class UploadPort {
  Future<Either<Failure, UploadReceipt>> submitCollections(List<CollectionPayload> batch);
}
```

Two implementations: `HttpUploadPort` coded to the guessed `/collection/bulk` contract, and `MockUploadPort` pointed at `tool/mock_server.dart`. The dev flavour uses the mock so the whole offline → queue → sync → confirm loop is demoable end-to-end; the release flavour uses HTTP and will 404 until the vendor delivers. Drain FIFO in batches, carry an `idempotencyKey` per entry so an ambiguous failure can't double-post, retry with backoff on `connectivity_plus` reconnect plus a manual **Sync now**.

Keep the guessed field names (`sourceBy: "M"`, `compulsorySavingSummaryId`, the `MM/dd/yyyy` transaction date) confined to one mapper class so the swap is mechanical.

## Build order

**Step 0a — Save this plan into the project.** ✅ Done — this file lives at `docs/in/COAST_MFI_Implementation_Plan.md`, following the existing `COAST_MFI_<Thing>` convention used by `COAST_MFI_Proposal.pdf` and `COAST_MFI_API.postman_collection.json`. It is the companion to the proposal: the proposal is what was sold, this is how it gets built.

**Step 0b — Scaffold.**
`flutter create --org net.coastbd --project-name coast_mfi --platforms android` inside `COAST_FOUNDATION/`, then `git init`. Resolve dependencies with `flutter pub add` rather than copying `astute-app`'s pins — those are stale for Flutter 3.41 / Dart 3.11 (`flutter_lints ^2`, `freezed ^2`, `flutter_bloc ^8`). Note **freezed 3.x changes class syntax** (`sealed`/`abstract`), so the `astute-app` freezed snippets need adapting, not copying. Copy across `analysis_options.yaml` (keeping `invalid_annotation_target: ignore`), the `l10n.yaml` shape, and the `flutter_gen` block.

**Step 1 — Core foundation.** Theme + placeholder palette, `AppDate`, `ApiEnvelope`, two Dios + `AuthInterceptor`, DI, go_router with `AppRoutes` enum, `AppBloc` (session + working date), the shared widget kit, en/bn ARB files.

**Step 2 — Milestone 1 · Auth.** Login screen, `AuthCubit`, secure token storage, splash auto-navigate, auto-logout on expiry, profile from `personal`, working-date picker on the dashboard.

**Step 3 — Drift + pull sync.** Schema, DAOs, export models from the captured fixture, the two-phase pull, sync screen with per-register progress. *This is the first point where the app does something real end-to-end.*

**Step 4 — Milestone 2 · Collection.** Group → member daily sheet from local joins, per-member entry (compulsory/voluntary savings, loan instalments, DPS/FDR), outbox write, sync engine, mock server, conflict + status UI.

**Step 5 — Milestone 1 · Member Entry & Loan Proposal.** The 4-tab member form and the loan proposal flow, sourcing components/purposes/groups/members from the local export. Field layout follows [COAST Foundation.pdf](../COAST%20Foundation.pdf) — the vendor's web screen. Both capture to drafts and queue to the outbox; **neither has a submit endpoint**, so both go through `UploadPort` behind their own payload types. Deliberately after Step 4 so they reuse a proven offline path.

**Step 6 — M3/M4 stubs.** Feature folders, routes and empty states for approvals and maps so navigation is complete, with an explicit "awaiting API" state rather than fake data.

**Step 7 — Release.** Icons/splash, ProGuard, signed AAB + APK, oldest-device TLS check.

## Verification

- `flutter analyze` clean; `dart run build_runner build --delete-conflicting-outputs` regenerates without conflict.
- **Live reads:** log in with the collection's credentials, confirm the token is read from `data.token`, and confirm a wrong password surfaces "Wrong password." as a form error rather than a crash — that path returns HTTP 404.
- **Sync:** run a full pull; assert 5 registers / 70 groups / 1543 members / 1271 loans land in Drift, and that register `7` syncs (proves ids aren't being iterated). Request a bogus `registerId=999` and confirm it warns rather than silently emptying.
- **Offline loop:** airplane mode → record collections across several members → confirm outbox rows are `pending` → restore connectivity with `tool/mock_server.dart` running → confirm the queue drains to `synced` and the status chip goes green. Kill the app mid-sync and confirm no duplicate or lost entries.
- **Dates:** unit-test `AppDate` under both `en` and `bn` locales — `request()` must emit `08/03/2026` and `display()` must emit `03 Aug 2026` in *both*.
- Widget tests for the collection sheet and amount entry; manual pass on a low-end device and a small screen.

## Open items for the vendor

These block delivery and are worth raising in writing now, since the proposal's timeline extends by any client-side delay (Section 9):

1. **The real collection upload route** — all three documented paths 404, along with field names, date format, `sourceBy`, and response shape.
2. **Member Entry and Loan Proposal endpoints** — absent from the collection entirely, including the cascade-location lookups.
3. **Action-level permissions** — login returns only a `role_id` per module, but Milestone 3's Checker → Approval → Disburse screens need Add/Edit/View/approve granularity.
4. **Member and group coordinates** — null for all 1543 members and 69 of 70 groups, so Milestone 4's map has no data behind it.
5. **A staging host and credentials** — the only host known is live production.
6. **Brand assets** — logo and exact hex codes.
7. Which of `token` / `authToken` is canonical.
