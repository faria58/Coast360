# Register sync (pull) · #F-03

**Status: Live.** Download side of the offline-first core.

## Purpose

Puts every register the officer can collect for onto the device: discover the register list, then download each register's full snapshot (groups, members, loans, report history) into the local Drift tables.

## Screens & routes

- `/sync` — Sync tab. Shows registers + per-register pull state, and the "all registers" button.
- Pull progress is streamed (`SyncProgress`) so the UI can show per-register status during a ~10 s / ~664 KB-per-register operation.

## Key files

- `features/sync/data/data_sources/remote/sync_remote_data_source.dart` — **two methods, not one with an optional arg**.
- `features/sync/domain/usecases/pull_sync_usecase.dart` — the orchestrator.
- `features/sync/domain/entities/sync_progress.dart` — per-register outcome states.
- `features/sync/presentation/cubit/sync_cubit.dart`, `presentation/screens/sync_screen.dart`.
- Persistence: `core/database/daos/sync_dao.dart` (`replaceRegisterData`, `upsertRegisters`), tables in `core/database/tables/sync_tables.dart` (see M-11).

## API interactions

Port **802** via `dataClient` (bearer `StoredSession.rawToken` — see M-10):

| Call | Purpose |
| --- | --- |
| `GET BulkProcess/Export` (no `registerId`) | discovery: returns only `registers[]` |
| `GET BulkProcess/Export?registerId=N` | full snapshot for one register |

The same endpoint behaving as two different calls is why **two methods** exist — collapsing them invites treating a discovery response as a full export, which would clear every register's local data on each sync.

## The API does not behave — rules that shape this feature

- **Register ids are non-contiguous and names don't encode them** (`registerId: 7` = "Reg-05"). Never iterate `1..n`; only request ids the server just listed.
- **An unknown `registerId` returns 200 with empty collections**, indistinguishable from an empty branch. An empty result never overwrites local data — reported as `RegisterSyncOutcome.empty`.
- **One register's failure must not abort the rest** — each is fetched and committed independently.
- **No delta/conditional requests** — no `since`, no ETag, so every pull is the full snapshot (~664 KB). Per-register refresh is the only lever (Blocker 6).
- **`replaceRegisterData` touches only server-owned tables**; `collection_records` and `outbox_entries` are never disturbed (see M-11).

## How it works

`call()` fetches the list, upserts registers, then downloads each in turn, streaming progress and replacing each register's snapshot inside a single transaction. `callForRegister()` validates the id against the just-listed set and pulls just that one register.

## Tests

- `features/sync/pull_sync_usecase_test.dart` — id validation, empty-result guard, partial-failure isolation.
- `features/sync/export_models_test.dart` — parses the **live 664 KB** `test/fixtures/export_register_1.json`, including its oddities.
- `features/sync/resync_preserves_work_test.dart` — a re-sync never disturbs recorded cash.

## Vendor dependencies

- Blocker 1b — **top blocker:** `registers: null` for the Credit and Development Officer role (via `dataClient`), which is this app's primary user. The add-register-by-id workaround lives on branch `feature/add-register-by-id`, not main.
- Blocker 6 — delta sync / conditional requests / gzip.