# Dashboard / Home · #F-02

**Status: Live.**

## Purpose

The home tab answers the three questions an officer opens the app with — what date am I working, how much have I collected today, and has it uploaded — before offering anything to tap.

## Screens & routes

- `/dashboard` — root of the Home bottom-nav branch (`StatefulShellRoute.indexedStack`). Pushes: drawer destinations (member entry, loan proposal, stubs) via the root navigator; tab switches keep each branch's stack intact.

## Key files

- `features/dashboard/presentation/screens/dashboard_screen.dart` (header, cards, helpers).
- `features/dashboard/presentation/widgets/modules_grid.dart`, `module_visuals.dart`.
- `core/widgets/working_date_chip.dart`, `core/widgets/currency_text.dart` (`MoneyText`), `core/widgets/stale_data_banner.dart`, `core/widgets/sync_status_chip.dart`.
- `core/services/working_date_service.dart`, `core/services/connectivity_service.dart`.
- DAOs: `core/database/daos/collection_dao.dart` and `sync_dao.dart` (read streams).

## How it works

- **Greeting header** (gradient) — officer's first name, office name, the working-date banner, and a live connection pill. Height is a shared pure function `dashboardHeaderHeight(context)` so the widget and its test compute the same number; it accounts for status-bar inset + font scale (see Tests).
- **Working date banner** — amber when not today (backdated). Tapping opens a date picker; deliberately displayed on every app bar, not hidden in settings, because a wrong date misfiles a whole day of cash.
- **Today card** — sum of `collection_records` for the working date, member count, and a pending-upload row that jumps to Sync. All live DB streams — no pull-to-refresh (a refresh gesture would only burn ~664 KB per register on data).
- **Data-on-device card** — member/group counts; an empty state links to Sync so an officer never heads out with nothing on the device.
- **Quick actions + modules grid** — actions shown per `ModuleAccess.can(MobileFeature.*)`; the full module list (including web-only ones) shown so a granted-but-not-mobile module reads as intentional, not broken.

## API interactions

None directly. Every figure is driven by local Drift streams; the only "network-adjacent" inputs are `ConnectivityService` for the pill and the drawer → Sync flows.

## Business rules & invariants

- Dashboard changes propagate the instant a collection is saved or a sync lands (IndexedStack keeps all branches alive).
- No pull-to-refresh; syncing belongs on the Sync tab.
- Brand clearly: `#006CB7` primary/blue, `#EF413A` danger/red for failed uploads — never reversed (see M-12).

## Tests

- `features/dashboard/dashboard_header_test.dart` — **must supply real insets via `tester.view.padding`**; a fixed-height layout that passes with zero padding overflows on a device.
- `features/dashboard/module_visuals_test.dart`.

## Vendor dependencies

None — the dashboard is entirely local. The member-geo/pending badges that would feed approvals/map are stubs (F-08, F-09).