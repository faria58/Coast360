# COAST MFI — Progress Report

**Date:** 07 Sep 2026
**Project:** COAST Foundation MFI Mobile Application (Android, Flutter)
**Plan being executed:** [COAST_MFI_Implementation_Plan.md](../in/COAST_MFI_Implementation_Plan.md)
**Code:** `coast_mfi/`

---

## 1. Status

Milestone 1 foundation is built and verified. The project scaffolds, compiles, tests green, and produces an installable Android build.

| Check | Result |
| --- | --- |
| `flutter analyze` | No issues found |
| `flutter test` | 82/82 passing |
| `flutter build apk --debug` | `app-debug.apk` built (exit 0) |
| Live API — login | 200, token read from `data.token` |
| Live API — register list | 200, 5 registers returned |
| Live API — register export | 200, 664 KB for `registerId=1` |
| Sign-in on device | Failed on first build; type-coercion bug fixed, rebuilt |

Real payloads for login, the register list and a full register export are captured under `coast_mfi/test/fixtures/` and parsed by the suite on every run, so a contract change fails a test rather than the app in the field. The stored login response has its JWTs redacted.

Toolchain: Flutter 3.41.6 / Dart 3.11.4, AGP 8.11.1, minSdk 24, targetSdk 36, appId `net.coastbd.coast_mfi`.

---

## 2. What has been built

### Core foundation
- **`core/utils/app_date.dart`** — the single point of date conversion. Display `dd MMM yyyy`, request `MM/dd/yyyy`, ISO 8601 parsing for export responses. Both formatters are pinned to the `en` locale, and dates persist as UTC epoch rather than formatted strings.
- **`core/network/`** — two Dio clients for the two ports; `ApiEnvelope` and `callApi()` decide success from the body's `statusCode`, never the HTTP status; `AuthInterceptor` attaches the bearer token and renews the session silently before expiry, serialising concurrent renewals; `TokenStore` holds the session in encrypted storage.
- **`core/database/`** — full Drift schema (10 tables) with indexes sized against real data volumes.
- **`core/services/`** — `WorkingDateService` (the global "Set Date"), `ConnectivityService`.
- **`core/widgets/`** — `MoneyText`, `AmountField`, `SyncStatusChip`, `WorkingDateChip`, `AwaitingApiScreen`.

### Milestone 1 — Authentication
Login screen, `AuthCubit`, encrypted token storage, splash with auto-navigation, involuntary-logout handling, officer profile, and the working-date picker.

### Milestone 1 — Member Entry and Loan Proposal
Both forms are complete and capture offline. Neither has a submission endpoint, so both queue locally and are reported in the sync centre as awaiting one — counted separately from collections, because "waiting for a connection" and "waiting for the vendor" are different problems and an officer should not be left wondering why a queue never empties.

**Loan Proposal** is in better shape than expected, because the export already carries everything it needs: group → member cascade, the member's savings and existing loans, 22 loan components and 131 purposes. The proposed-amount validation uses each component's real `minimumLimit`/`maximumLimit` from the server rather than a hardcoded band, and the officer sees the applicable range as they type. The whole form works with no signal.

**Member Entry** is a four-step form matching the web tabs (General, Address, Others, Identifier), with per-step validation and NID/phone format checks — a mistyped NID is otherwise only discovered at approval.

One deliberate limitation: **the address step is free text, not a cascade.** The web form cascades division → district → upazila → union, but no lookup endpoint exists for those lists, and generating the hierarchy locally would produce values the server would reject. The export's own `presentAddress` is free text too, so this matches the data as it actually is. It becomes a cascade when the lookups are published. Photo capture is likewise deferred until the server specifies how images should be sent.

### Dashboard access control
The dashboard is built from the officer's `modules[]` rather than a hardcoded menu.

The mapping is not one-to-one, and deliberately so: login returns the **web** system's back-office modules (Administration, Global Setup, Human Resources, Micro Finance, Accounts), not mobile screens. Rendering that list directly would produce a menu of things this app does not implement. Instead every field feature — Collection, Member Entry, Loan Proposal, Approvals, Map — is gated on the officer holding **Micro Finance (`mf`)**, and the other modules they hold are listed on the dashboard under "Also available on the web system" so it is clear the app is not hiding access they know they have. Sync stays available regardless, since an officer must always be able to push work already saved on the device.

An account without `mf` gets an explicit "No field modules" card rather than an empty screen that reads as a broken app.

**This gates visibility only, not actions** — see blocker 3. The response carries a role per module and nothing finer, so the app can tell that this officer works in Micro Finance but not whether they may *approve* a loan as opposed to view one.

### Milestone 2 — Offline mode and Collection
Register picker → group list with per-group progress → daily sheet → collection entry, all reading from the local database with no network involved.

**Saving is the design centre.** Tapping Save writes the outbox entry and the domain record in a single Drift transaction and returns — it makes no network call and cannot fail for connectivity reasons. That is deliberate: the figure represents cash the officer is physically holding.

The queue then drains on demand from the sync centre, which lists every entry with its state, attempt count and last error, so an officer can tell a supervisor precisely which collections have not reached the server.

Behaviours covered by tests:
- Offline or route-missing failures **keep entries queued** — never consumed. Only a definite server rejection parks one as failed.
- Entries left mid-flight by a crash are retried under their **original idempotency key**, rather than being assumed sent or lost.
- Re-saving a member on the same working date **replaces** the entry rather than creating a second cash record, and withdraws the superseded one from the queue.
- Only keys the server acknowledged are marked synced, so a half-landed batch does not mark the rest delivered.

Because every upload route 404s, the loop runs against a mock adapter in debug builds (`--dart-define=MOCK_UPLOAD=false` targets the real endpoint to see how a missing route is reported). Switching to the real route changes one adapter class.

### Navigation and visual design

**Login** is a branded gradient header with the form card lifted over its lower edge, which keeps the inputs and the button in the lower half of the screen — thumb reach on the large, cheap handsets field officers carry. The header shrinks when the keyboard opens so fields are never pushed out of view. Two things beyond credentials happen here: the **language switch** (English / বাংলা), placed on the first screen because putting it in settings would mean signing in through a language you may not read in order to change it; and an **offline notice**, since sign-in is the one action in the app that genuinely needs a connection.

**The signed-in shell** is `StatefulShellRoute.indexedStack` — bottom navigation with three tabs, each keeping its own navigator. That is what lets an officer part-way down a group's daily sheet check the sync tab and return to the same scroll position rather than a rebuilt list.

The split between bottom bar and drawer follows how the day actually goes:

- **Bottom tabs** — Home, Collection, Sync. The collection loop runs 20–70 times a day, and checking that work uploaded is constant. These earn permanent targets.
- **Drawer** — Member Entry, Loan Proposal, Approvals, Map, language, sign out. Occasional tasks that should not compete for the most valuable positions on screen. The two blocked features carry a "Soon" badge in the menu itself, so nobody is sent to a dead end without warning. The drawer header shows the officer's name, designation and **office** — `officeId` is stamped on every collection they upload, so if they are signed in to the wrong branch, this is where it would be noticed.

**Home** answers the three questions an officer opens the app with — what date am I working, how much have I collected today, has it uploaded — before offering anything to tap. The working date sits in the header and turns amber when it is not today. A card warns when no member data is on the device at all, since heading out unsynced means a wasted trip and the failure is otherwise invisible until a group opens empty.

### Shell
go_router with an auth-driven redirect, Material 3 theme against a documented placeholder palette, and English + Bangla ARB files. Milestone 3 and 4 routes exist and render an explicit "awaiting API" state rather than fabricated data.

---

## 3. Findings from the live API

> **The single most important finding: this API is inconsistent about JSON types, and it will crash a naive parser.**
> It sends the same logical kind of value as a number in one field and a quoted string in the next — sometimes within one object. Two instances have already been hit, one of which blocked sign-in entirely. Every numeric field in the app now decodes through a lenient converter, and both payloads are parsed by the test suite on every run.

A real export was captured to `coast_mfi/test/fixtures/` and the schema was built from it rather than from the written spec. Several things differ from what the spec implies:

0. **Login sends `userId` and `role_id` as quoted strings, next to bare-number integers.** In one response:

   ```json
   "personal": { "userId": "4899", "employeeId": 605, "office_id": 93 },
   "modules":  [ { "module_id": 1, "role_id": "18" } ]
   ```

   `userId` and `role_id` are quoted; `employeeId`, `office_id` and `module_id` are not. A direct `as int?` cast threw inside the login decode, which surfaced to the user as *"could not read the server response"* with no way past the sign-in screen. **Found by running the app, not by reading the spec.** Fixed and covered by `test/features/authentication/login_response_test.dart`.

   The login response also carries fields the spec does not list: `emp_code`, `office_type`, `office_type_id`.

0b. **`role_id` is a *set* of ids hiding in a scalar-looking field.** Four modules return `"18"`, `"19"`, `"20"`, `"27"` — but the Accounts module returns **`"22,31"`**:

   ```json
   { "module_id": 1, "role_id": "18"    },
   { "module_id": 6, "role_id": "22,31" }
   ```

   Read as a single integer, the multi-role row parses to nothing and the officer's Accounts roles vanish with no error raised. It is now modelled as `List<int>`. This matters more than it looks: once the vendor supplies action-level permissions, roles are what they will hang off, and a parser that silently drops half of them would grant the wrong rights.

1. **Register ids are non-contiguous *and* their names do not match them.** The account returns ids `1, 2, 3, 4, 7`, and `registerId: 7` is named **"Reg-05"**. Neither the id sequence nor the name can be used to infer the other — the register list is the only source of truth.

2. **`due` is the only reliable loan figure.** Across 360 loans in register 1: `target` is null for 343 (95%) and `realizableAmount` for 296 (82%), while `due` is never null. The collection sheet must pre-fill from `due`.

3. **`due` can be negative.** One member carries a due of **−2000**, an overpayment credit. The amount entry must not offer to "collect" a negative figure, and any group total must handle it.

4. **`generalSaving` can be null** (1 member in 418), so the savings columns are nullable rather than defaulted.

5. **`termSavings[]` is empty for every member in every register.** The DPS/FDR shape has still never been observed, so the schema stores the raw JSON verbatim rather than inventing columns that would need a migration later.

6. **The export mixes JSON types on the same field — this crashes a naive parser.** Group 81 in register 1 returns `{"longitude": "19", "latitude": "21"}` as *quoted strings*, while all 69 other groups send `null`. A plain `as double?` cast throws on that one row and aborts the entire register's sync, losing all 418 members because of a single bad value upstream. All numeric fields now decode through a lenient converter. This was found by parsing the real payload; no amount of reading the spec would have surfaced it.

   That coordinate is also junk: Bangladesh spans roughly lat 20.5–26.7, lon 88.0–92.7, so longitude 19 sits in central Africa. The map feature therefore has **no** usable coordinates — not even the one group that appears to have them.

7. Confirmed as documented: `showingComponentId` null throughout, no member has coordinates, max 2 loans per member, `summaryId` unique across members, all member `groupId`s resolve within their register.

8. Reference data now known: `paymentFrequency` ∈ {W, M, B, S}, `loanType` ∈ {G, P}, and every loan component carries a real `minimumLimit`/`maximumLimit` — which is what the loan proposal form's amount band will validate against.

These facts are locked into `test/features/sync/export_models_test.dart`, which parses the captured 664 KB payload on every test run. If the vendor changes the contract, that suite fails loudly rather than the app failing quietly in the field.

---

## 4. Deviations from the plan

| Change | Reason |
| --- | --- |
| Dropped `retrofit` | Every response passes through `callApi()` for envelope handling, so retrofit only added an `HttpResponse` wrapper with no benefit. Data sources call Dio directly. |
| `flutter_secure_storage` pinned to 10.3.1 | Version 11 compiles against Android SDK 37. The installed platform is named `android-37.0` and AGP 8.11 looks for `android-37`, so the build cannot resolve it. Revisit when AGP is upgraded. |
| Single freezed model instead of entity + model + `fromEntity` | The reference pattern in the existing house codebase repeats every field three times. Freezed 3 expresses the same layering without the duplication. |
| Plan file placed in `docs/in/` | Correcting an initial misread of the requested location. |

---

## 5. Blockers — vendor action required

Unchanged from the plan, and all still open. Items 1–3 block delivery of committed milestones:

1. **The real collection upload route.** All three documented `/collection/*` paths return 404, along with the field names, date format, `sourceBy` convention and response shape.
2. **Member Entry and Loan Proposal endpoints** — absent from the collection entirely, including cascade-location lookups.
3. **Action-level permissions.** Login returns only a `role_id` per module, but Milestone 3's Checker → Approval → Disburse screens need Add/Edit/View/approve granularity.
4. **Member and group coordinates** — null throughout, so Milestone 4's map has no data.
5. **A staging host and credentials** — only live production is known.
6. **Brand assets** — logo and exact hex codes. The app currently ships a documented placeholder palette confined to one file.
7. Which of `token` / `authToken` is canonical.

---

## 6. Next steps

1. Export models and DAOs generated from the captured fixture.
2. Two-phase pull sync (register list → per-register export) with the non-contiguous-id and empty-result guards, plus the sync centre screen.
3. Milestone 2 collection module: daily sheet, collection entry, outbox, sync engine, and the local mock server standing in for the 404'd upload route.
4. Milestone 1 Member Entry and Loan Proposal forms.
