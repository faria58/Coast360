# Upload queue (outbox / push) · #F-05

**Status: Live client-side; upload route deployed 18 Sep 2026 but no successful POST has ever been made** (only host is production, Blocker 8).

## Purpose

Takes the work recorded offline (collections, member registrations, loan proposals) off the device once a connection returns, in order, without losing or double-applying cash.

## Key files

- `core/database/tables/outbox_tables.dart` — `OutboxEntries`, `CollectionRecords`; `OutboxType { collection, memberEntry, loanProposal }`, `OutboxStatus { pending, inFlight, synced, failed }`.
- `core/database/daos/collection_dao.dart` — the collection-side DAO: `saveCollection`, `pendingEntries`, `markInFlight/markSynced/markRetryable/markFailed`, `recoverInterrupted`, `watchOutboxDetailed`, `pendingSummary`.
- `core/database/daos/submission_dao.dart` — `enqueue` for member entries & loan proposals.
- `features/collection/domain/usecases/push_outbox_usecase.dart` — the drain loop.
- `features/collection/domain/entities/collection_payload.dart`, `features/collection/domain/upload_port.dart` (the seam), `features/collection/data/http_upload_port.dart` (prod), `.../mock_upload_port.dart` (dev).
- `features/sync/presentation/widgets/outbox_section.dart`, `outbox_detail_sheet.dart`; `sync_cubit.dart`.

## API interactions

| Client | Endpoint | Note |
| --- | --- | --- |
| `dataClient` (802) | `POST collection/bulk` | `HttpUploadPort` path; mock binds under `MOCK_UPLOAD` in dev (injection.dart) |

**Real response shape (deployed 18 Sep):** per item — `[{ memberId, Message, statuscode }]`. Note: that `statuscode` is **not** the envelope's `statusCode` (see M-10). `HttpUploadPort` currently treats acceptance as whole-batch; when the per-item shape is wired in, only the receipt logic changes — the return type already allows partial acknowledgment.

Upload only drains **collections**. Member entries and loan proposals share the queue but have **no endpoint at all** (Blocker 2), so `pendingEntries` filters on `OutboxType.collection` and the sync centre counts them separately (`awaitingEndpointCount`).

## Business rules & invariants (do not refactor away)

- **Outbox FIFO needs the `id` tiebreaker.** Drift stores `DateTime` as whole seconds, so two entries saved in the same second tie on `createdAt`; order by `createdAt` then `id`, always.
- **`saveCollection` never touches the network** (F-04) — the queue is the system of record and must not lose anything.
- **Idempotency keys** per entry, preserved across retries (server has no dup protection — client-side bookkeeping, Blocker 7).
- **Crash recovery:** an entry left `inFlight` may or may not have landed — `recoverInterrupted()` returns it to `pending` under the *same* idempotency key.
- **Partial acknowledgment:** only accepted keys are marked `synced`; unacknowledged entries go back to `pending`, never dropped.
- **Members & proposals listed but not drained** — a member entry must not be sent (no route, guaranteed failure). It stays queued and visible.
- Batch size 25; retryable failures keep their entries queued; only a definite server rejection parks an entry `failed`.

## Editing and deleting queued work (TASK-002)

From the Sync screen's detail sheet (`outbox_detail_sheet.dart`, through `EditQueuedEntryUsecase`):

- **Only `pending` and `failed` entries can change** — `editBlockedBy` in `core/database/daos/outbox_edit.dart` is the one rule; `OutboxEntryView.isEditable` uses it. `inFlight` and `synced` are read-only, and the sheet says why.
- **The status is re-checked inside the DAO transaction** (`replaceQueuedCollection`, `deleteQueuedCollection`, `SubmissionDao.deleteQueued`). An entry the push picks up between opening and saving is refused (`EditOutcome.sending` / `uploaded`), never changed under it.
- **An edit updates rows in place** — same `id`, idempotency key, `created_at` and `working_date`, so FIFO position and the entry's date are kept. A `failed` entry returns to `pending` with `last_error` cleared.
- **The edit form is seeded from the queued payload**, not the daily-sheet record: only the payload keeps the per-loan split, rebates and each DPS. Editing is refused (delete still allowed) if a re-sync removed the member or a loan/DPS the payload names.
- **Delete** removes a collection's outbox row *and* its daily-sheet record; member entries and loan proposals lose only the outbox row. Always after a confirmation.
- When `attempts > 0` the sheet warns the entry may already have reached the server.
- **All three entry types can be edited**: a collection in the collection form over the Sync screen; a new member and a loan proposal in their own full forms (`member_entry.md`, `loan_proposal.md`), which save back over the queued entry.
- **Queued members are still not drained** by the push (TASK-003 §8 SP-1) — only an edit-and-save from the Sync screen sends one.
- `CollectionPayload.fromJson` is the single decoder for a queued collection, used by both the push and the edit. The push's old decoder dropped `dps`/`fdr` (TASK-001 report, SP-1) — fixed.

## Tests

- `test/features/collection/offline_loop_test.dart` — queue order within a second (the `id` tiebreaker), idempotent retry, crash recovery.
- `test/features/sync/outbox_view_test.dart`, `resync_preserves_work_test.dart` (re-sync never disturbs queued cash).

## Vendor dependencies

- Blocker 1 (resolved 18 Sep) — routes now return 405/400 instead of 404; still no successful POST.
- Blocker 7 — server-side duplicate keyed on `(memberId, transactionDate)`; `statuscode` reason codes; stale `loanSummaryId` behaviour.
- Blocker 8 — test host before writing real collections to production.