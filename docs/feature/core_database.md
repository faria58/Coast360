# Local database · #M-11

**Status: Live.** Drift, single schema version 1, `coast_mfi.db`. `core/database/`.

## Schema (10 tables)

`core/database/tables/sync_tables.dart` — mirrors `BulkProcess/Export` as captured 07 Sep 2026 (`test/fixtures/export_register_1.json`), not the written spec:

| Table | Key | Notes |
| --- | --- | --- |
| `Registers` | id PK | `lastSyncedAt`, server `transactionDate` |
| `Groups` | id PK, `registerId` | `latitude`/`longitude` null for 69/70 groups (F-09) |
| `Members` | id PK, `groupId`, denormalised `registerId` | name/code/contact/presentAddress; lat/lng always null; `generalSaving` folded in as `compulsory`/`voluntary*` |
| `MemberLoans` | `summaryId` PK (unique across members, and the upload's id) | `due` always present, **can be negative** (credit); `target`/`realizableAmount` mostly null |
| `TermSavings` | autoincrement id | **empty for every member in every register** — raw JSON stored verbatim rather than inventing columns (avoid a future migration) |
| `MemberReports` | autoincrement id | largest table: 20,383 rows |
| `LoanComponents` | server id PK | proposal amount band `minimumLimit`/`maximumLimit`; shared across registers |
| `LoanPurposes` | server id PK | shared across registers |

`core/database/tables/outbox_tables.dart` — the durable queue + the domain record:

| Table | Key | Notes |
| --- | --- | --- |
| `OutboxEntries` | id autoincrement | **FIFO order is `createdAt` then `id`** — Drift stores `DateTime` as whole seconds, so the id is a required tiebreaker; `payloadJson` built at save-time; `idempotencyKey` UNIQUE, preserved across recovery; `status` in {pending, inFlight, synced, failed} |
| `CollectionRecords` | id autoincrement | `UNIQUE (member_id, working_date)` prevents double-tap double-books; `totalAmount` stored, not recomputed; separate table so the queue can be pruned without erasing the day's record |

## DAOs

`core/database/daos/` — `sync_dao.dart` (pull/replace, member search streams, loan lookup for the proposal form), `collection_dao.dart` (save/outbox lifecycle, daily-sheet watches, summaries), `submission_dao.dart` (generic enqueue for member entries + loan proposals).

## Rules that shape the schema

- **`replaceRegisterData` touches only server-owned tables** — `collection_records` and `outbox_entries` are untouchable on re-sync (F-03 invariant).
- **`saveCollection` is one Drift transaction writing outbox + record** with no I/O an officer's cash depends on (F-04).
- **Amounts are REAL** because that is what the API sends (`6694.87`); values are ≤ ~110,000, far inside exact-2-decimal-double range, so it round-trips the server's figures without introducing a conversion.
- **`PRAGMA foreign_keys = ON`** in `beforeOpen` (Drift doesn't enable it by default); the schema relies on member/group/register relationships being real — hence `clearAllData` deletes children first.
- **Indexes sized against live data** (1,543 members, 1,271 loans, 20,383 reports): `idx_members_{group,register,name,code}`, `idx_groups_register`, `idx_loans_member`, `idx_reports_member`, `idx_outbox_status` (the drain loop polls it), `idx_collections_date (working_date, group_id)` — otherwise member search is a full scan per keystroke below this size.
- **`clearAllData()`** — one transaction, children first (FKs on), wipes all 10 tables. Called on sign-out and on sign-in as a different officer: the sync tables hold ~1,500 members' PII that must not survive a session switch, and the new officer must never open someone else's daily sheet. Queued work does **not** survive by design here (see F-01) — collections live in `OutboxEntries` + `CollectionRecords`.

## Codegen

Run `dart run build_runner build` after **any** drift/freezed/`@JsonSerializable` change — a forgotten run fails later in `*.g.dart`, not at your edit. `schemaVersion` stays 1.

## Tests

- DAO tests run against in-memory DB via `AppDatabase.forTesting` (`driftDatabase` overload). See `resync_preserves_work_test.dart` (replaceRegisterData isolation), `offline_loop_test.dart` (save → queue order, crash recovery), logout wipe tests.