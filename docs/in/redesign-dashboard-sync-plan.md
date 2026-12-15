# Plan — Sync-first dashboard, account-type branching, drawer-only navigation

Source feedback: `docs/in/feedback-client.md`.

## Goal

Reshape the post-login experience so the app stops presenting a menu of modules and a bulk "sync everything", and instead:

- Lands on a **dashboard** that shows only what matters: a **Sync call-to-action** if nothing is downloaded yet; otherwise today's collection totals, entry buttons, and an **upload alert** when work is queued.
- Branches the account type off the **discovery** response (`BulkProcess/Export` with no `registerId`):
  - **Managerial account** — response has a non-empty `registers[]` → many registers. Download **one register at a time** (per-register button); no bulk sync.
  - **Field / CDO account** (e.g. `7700` / `Coast@123#`) — `registers` is null/empty **but the same response carries all `groups` + `members`** → store under `registerId 0` and collect group-by-group; no register sync at all.
- Shows **Collection + Member entry only when there are members on the device**.
- Removes the **Loan proposal** entry point, the **"Your modules"** grid, the drawer items **Loan proposal / Approvals / Map**, and the **three-tab bottom navigation** (navigation becomes drawer-only).

## Key facts this design relies on (already true in the code)

- `SyncRemoteDataSource.fetchDiscovery()` = `BulkProcess/Export` (no `registerId`); `fetchRegister(id)` = with `registerId` (`lib/features/sync/data/data_sources/remote/sync_remote_data_source.dart`).
- `PullSyncUsecase.call()` already calls `_saveLookupsFromExport()`, which upserts `groups` + `members` + lookup dropdowns even when `registers` is empty (`lib/features/sync/domain/usecases/pull_sync_usecase.dart:171`). Field-account storage therefore already works — tests `saves discovery members into database…` and `populates lookups…when registers is null/empty` pin it.
- `SyncDao.upsertGroups/upsertMembers` default `registerId = 0`, so discovery members land under register `0`.
- `SyncDao` already exposes `watchRegisters()`, `watchMemberCount()`, `watchGroupCount()`.
- `SyncCubit.pullRegister(register)` + `PullSyncUsecase.callForRegister()` already do a safe single-register download (empty-result guard included).
- `ScaffoldWithNavigation.scaffoldKey` / `openDrawer()` allow any screen to open the shell drawer.

## Changes

### 1. Navigation — drawer only, no bottom bar
File: `lib/config/router/scaffold_with_navigation.dart`
- Delete the `bottomNavigationBar: NavigationBar(...)` on the shell `Scaffold` (keep `drawer`, `body: shell`).
- Rewrite the drawer list to: **Dashboard** (home), **Sync**, **Collection**, **Member entry** (with the existing `access.can(MobileFeature.memberEntry)` gate), then the existing `_LanguageItem` and Logout. Remove the **Loan proposal**, **Approvals**, **Map** items and the `_PendingBadge` divider block.
- Drawer navigation for branch destinations (Dashboard/Sync/Collection) should use `context.goNamed(...)` (switches the shell branch); Member entry stays `context.pushNamed(...)` (root navigator).
- Keep `_DrawerHeader`, `_DrawerItem`, `_DrawerDivider`, `_LanguageItem`, `_confirmSignOut` as-is.

File: `lib/config/router/router.dart`
- No structural change needed; the `StatefulShellRoute.indexedStack` stays (it still gives Collection its own nested stack). The `loanProposal` / `approvals` / `locationMap` routes remain registered but unreachable from the UI. Confirm `AppRoutes` enum untouched.

### 2. Menu button on the branch screens (bottom bar is gone)
Since only `DashboardScreen` currently draws a hamburger, add a leading menu `IconButton` (`Icons.menu`, `onPressed: ScaffoldWithNavigation.openDrawer`) to the `AppBar` of:
- `lib/features/sync/presentation/screens/sync_screen.dart`
- `lib/features/collection/presentation/screens/collection_registers_screen.dart`
- `lib/features/collection/presentation/screens/collection_groups_screen.dart`
- `lib/features/collection/presentation/screens/collection_sheet_screen.dart`

### 3. Sync use case — discovery only
File: `lib/features/sync/domain/usecases/pull_sync_usecase.dart`
- Change `call()` so it performs **discovery only**: `fetchDiscovery()` → `_saveLookupsFromExport(export)` (upserts registers? no — add `_dao.upsertRegisters(registers)` for the managerial case) → emit `SyncProgress(finished: true, …)`. **Remove the per-register download loop** (`fetchRegister` must no longer be called from `call()`).
- Keep `callForRegister()` and the private `_download()`/empty-guard exactly as they are (per-register downloads).
- Keep the hard failure when discovery itself fails.
- Signal the field-account case: extend `SyncProgress` (`lib/features/sync/domain/entities/sync_progress.dart`) with `discoveredMembers` (int) — set to the number of members seen in discovery. `noRegistersAssigned` becomes `registers.isEmpty && discoveredMembers == 0` (so a CDO with members is *not* shown the "no registers" notice).
- Add `final int discoveredMembers` to the `SyncProgress` constructor + `props`.

### 4. Sync cubit
File: `lib/features/sync/presentation/cubit/sync_cubit.dart`
- Add a `_syncDao.watchMemberCount()` subscription → new `SyncViewState.memberCount` field (+ `copyWith`).
- `pull()` (the discovery action) is unchanged in signature but now drives the discovery-only `call()`.
- Keep `pullRegister()`.

### 5. Sync screen
File: `lib/features/sync/presentation/screens/sync_screen.dart`
- Pull section:
  - Single button, always labelled `l10n.actionSyncNow` (drop the `syncAllRegisters` label branch). This button runs **discovery**.
  - Hide `_RegisterList` when `state.memberCount > 0 && state.registers.isEmpty` (field account — nothing to download per register); instead show a short "members are synced" note.
  - Show `_NoRegistersNotice` only when `progress.noRegistersAssigned` is true (now meaning: no registers **and** no members).
  - Keep per-register rows/`IconButton` for single-register download.
- Push section unchanged (collections upload + member approval).

### 6. Dashboard
File: `lib/features/dashboard/presentation/screens/dashboard_screen.dart`
- Remove the **"Your modules"** section + `ModulesGrid` import/usage, and delete `_DataOnDeviceCard`/`_Stat` (superseded by the CTA).
- Remove the **Loan proposal** `_ActionTile` from `_QuickActions`.
- New body logic (keep `_GreetingHeader`):
  - Watch `SyncDao.watchMemberCount()` and `watchRegisters()`.
  - **`members == 0`** → render a single prominent **Sync CTA card** and nothing else below the header:
    - `registers` empty → "No data on this device — Sync now" (field/never-synced).
    - `registers` non-empty → "Download a register to start collecting" (managerial, list loaded, none downloaded yet).
    - Tapping goes to the Sync branch (`context.goNamed(AppRoutes.sync.name)`).
  - **`members > 0`** → render:
    - `_TodayCard` (collected today + the existing `_PendingRow`).
    - A **`_UploadAlert`** card when `CollectionDao.watchPendingCount() > 0` ("N items waiting to upload" + an **Upload now** button → Sync branch).
    - `_QuickActions` with **Collection** and **Member entry** only (both gated on members existing; keep the `access.can(memberEntry)` gate for the member tile).
- Remove the now-unused `modules_grid.dart` usage (leave the file or delete it; deleting also removes `module_visuals` usage — check `test/features/dashboard/module_visuals_test.dart`, which tests the file directly and can stay if the file stays).

### 7. Collection entry for a field account (no registers)
File: `lib/features/collection/presentation/screens/collection_registers_screen.dart`
- When `registers.isEmpty` **and** `watchMemberCount() > 0` → auto-navigate (post-frame) to `AppRoutes.collectionGroups` with `registerId: '0'`, mirroring the existing single-register auto-skip. Only show `_NothingSynced` when both registers and members are empty.

### 8. Localisation
Files: `lib/config/l10n/app_en.arb`, `lib/config/l10n/app_bn.arb` (+ run `flutter gen-l10n`)
- Add keys: `dashboardSyncCtaNone`, `dashboardSyncCtaDownloadRegister`, `dashboardUploadAlertTitle` (`{count}`), `dashboardUploadNow`, `syncMembersSyncedNote`. Remove or leave `syncAllRegisters` (unused after this change — remove from both ARBs to keep `untranslated_bn.txt` clean).

### 9. Demo backend (so demo mode matches the live field account)
File: `lib/core/demo/demo_backend.dart` — `_export()`: for the CDO branch (`_signedInAsCdo`), return `groups` + `members` from a register in `store['exports']` (under `registerId 0` path) instead of `null`, so demo sign-in as `7700` exercises the field-account dashboard/sync.

## Tests to update / add

- `test/features/sync/pull_sync_usecase_test.dart`: the bulk tests (`requests exactly the ids the server listed`, `one register failing does not abort the others`, `emits per-register progress`) no longer apply to `call()` — move the download/empty-guard assertions onto `callForRegister()`, and add a `call()` test asserting it performs **discovery only** and calls `fetchRegister` never.
- `test/features/sync/sync_cubit_test.dart`: `_FakePullSyncUsecase.call()` signature is unchanged; add `memberCount` expectations if asserted.
- Add a `SyncProgress`/`discoveredMembers` assertion to the discovery-member test (no `noRegistersAssigned` when members exist).
- Optional: a widget test for the dashboard branching (mirror the `dashboard_header_test.dart` style, but it needs the DI graph — prefer a small standalone widget test of the CTA/branch widget if extracted).

## Verification

1. `flutter analyze` — must stay clean.
2. `dart run build_runner build` (only if entities/DI change — `SyncProgress` is plain, so likely not needed; run if `injection.config.dart` is touched).
3. `flutter gen-l10n` after ARB edits; confirm `untranslated_bn.txt` stays `{}`.
4. `flutter test` — all suites green (update the sync tests above).
5. Manual, demo mode (`flutter run --dart-define-from-file=.env` with `DEMO_DATA=true`):
   - Sign in as a **managerial** user → dashboard shows *Download a register to start collecting*; Sync lists registers; downloading one is per-row; no bulk button; once downloaded, dashboard shows today card + Collection/Member buttons.
   - Sign in as **CDO** `7700` → discovery returns members → dashboard shows today card + Collection/Member buttons, Sync shows no register list; Collection opens groups directly (`registerId 0`); queue a collection → dashboard shows the Upload alert.
   - Drawer has only Dashboard / Sync / Collection / Member entry / Language / Logout; no bottom bar.
6. Manual, live (⚠️ every run uploads to production — do not trigger an upload unless intended): verify `BulkProcess/Export` for `7700` returns `groups`/`members` with `registers` null, matching the field-account path.

## Deliverable file

After implementation, save a copy of this plan to `docs/in/redesign-dashboard-sync-plan.md` (the plan-mode file lives at `~/.commandcode/plans/redesign-dashboard-sync.md`).
