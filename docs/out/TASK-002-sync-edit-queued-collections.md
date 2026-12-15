# TASK-002 Report — sync-edit-queued-collections

| Item | Detail |
|---|---|
| Task file | docs/in/TASK-002-sync-edit-queued-collections.md |
| Task version implemented | 1.0 |
| Date | 06 Oct 2026 |
| Branch | task/TASK-002-sync-edit-queued-collections |
| Commits | not yet — awaiting Riadul's go-ahead |
| Merged into `develop` | no — review required (queued cash records) |
| Outcome | **Done** |

---

## 1. Summary

On the Sync screen, a collection that is *waiting* or *failed* can be **edited** or **deleted**:
- **Edit** opens the normal collection form, filled from the queued request: each loan, rebate, DPS and refund. Saving updates the entry **in place**, so it keeps its queue position, idempotency key and working date. A failed entry returns to waiting.
- **Delete** asks first. Deleting a collection removes its daily-sheet record too.
- Member entries and loan proposals can be **deleted**. A note says editing them is coming.
- Entries being sent or already uploaded are read-only, and the sheet says why.
- If an entry has been tried before, the sheet warns that it may have reached the server.

The upload's decoder now keeps `dps`/`fdr`, which fixes TASK-001's SP-1.

## 2. Files changed

| Action | Path | Note |
|---|---|---|
| created | `lib/core/database/daos/outbox_edit.dart` | `EditOutcome`; `editBlockedBy`, the one rule for which statuses may change |
| created | `lib/features/sync/domain/usecases/edit_queued_entry_usecase.dart` | load/save/delete; the `QueuedEntryEditor` interface; `NotEditableReason` |
| modified | `lib/core/database/daos/collection_dao.dart` | `replaceQueuedCollection`, `deleteQueuedCollection` (guarded, transactional, in-place); `CollectionBeingSent` guard in `saveCollection`; `OutboxEntryView.isEditable` |
| modified | `lib/core/database/daos/submission_dao.dart` | `deleteQueued` (guarded) |
| modified | `lib/features/collection/domain/entities/collection_payload.dart` | `CollectionPayload.fromJson` — the single decoder, lenient, keeps `dps`/`fdr` |
| modified | `lib/features/collection/domain/usecases/push_outbox_usecase.dart` | uses `fromJson` (SP-1 fixed) |
| modified | `lib/features/collection/domain/entities/member_collection_form.dart` | `seed(queued:)`; `buildCollectionPayload`, the shared form→payload mapping |
| modified | `lib/features/collection/presentation/cubit/collection_sheet_cubit.dart` | uses `buildCollectionPayload`; `save`/`saveEntry` return `false` when refused |
| modified | `lib/features/collection/presentation/screens/collection_sheet_screen.dart` | snackbar when a re-save is refused mid-upload |
| modified | `lib/features/collection/presentation/widgets/member_collection_detail_sheet.dart` | optional `queued` passed to the form |
| modified | `lib/features/sync/presentation/cubit/sync_cubit.dart` | implements `QueuedEntryEditor` |
| modified | `lib/features/sync/presentation/widgets/outbox_detail_sheet.dart` | Edit/Delete, notes, confirm/edit/save flows; `_AmountRow` overflow fix (§7) |
| modified | `lib/features/sync/presentation/widgets/outbox_section.dart` | passes the cubit to the sheet |
| modified | `lib/core/di/injection.config.dart`, `lib/config/l10n/*` | regenerated; 14 strings |
| created | `test/features/sync/edit_queued_entry_test.dart` | T01–T11 + 2 extra |
| created | `test/features/sync/outbox_detail_sheet_test.dart` | T12–T15 |
| modified | `test/features/collection/offline_loop_test.dart` | T16 |
| modified | `docs/feature/outbox_push.md`, `collection_sheet.md`, `owner-brief/collection.md`, `README.md`; `CLAUDE.md`, `AGENTS.md`, `README.md` | rules, counts |

## 3. Database

- Migration: None (`schemaVersion` 2).
- Config keys seeded: none.

## 4. API changes

| Method & path | Change | docs/api file updated |
|---|---|---|
| none | The push decoder now keeps `dps`/`fdr` (bug fix, no contract change) | n/a |

## 5. Tests

| Run | Command | Result |
|---|---|---|
| This task | `flutter test --plain-name "[TASK-002]"` | 21 passed |
| Regression | `flutter test --plain-name "[TASK-001]"` | 20 passed |
| Lint | `flutter analyze` | No issues |
| Full suite | `flutter test` | **339 passed** (was 316), 0 failed |

| Test id | Status | Note |
|---|---|---|
| T01–T16 | pass | T12 covers pending, failed, inFlight, synced and a loan proposal; T15 runs at 1.0× and 2.0× |

Extra tests beyond the task: the use case loads an editable collection with the queued loans; saving keeps the entry's working date, office and summary ids.

## 6. Manual checks

| ID | Done by | Result / steps for Riadul |
|---|---|---|
| TASK-002-M01…M07 | Riadul (pending) | As in the task file, in demo mode (`main (demo)`, 4899 / 1234) |

## 7. Deviations from the task

- **`QueuedEntryEditor` interface.** The detail sheet is a modal route outside the Sync screen's providers, and testing it against a real `SyncCubit` needs the whole sync stack. So the sheet takes this small interface, which `SyncCubit` implements. The cubit still exposes the edit, as the task asked.
- **One extra string**, `outboxCannotRead`, for an entry whose saved data can't be decoded.
- **`_AmountRow` overflow fixed. This bug predates the task.** T15 found that the detail sheet's amount row overflowed on a 320 px phone, even at 1.0× text, because the label couldn't wrap. It is now a `Wrap`: label and amount sit side by side when they fit, and the amount drops below otherwise. Amounts are still never shortened.
- **`CollectionSheetCubit.save` / `saveEntry` now return `bool`** (`false` = refused mid-upload) instead of `void`.

## 8. Spec problems found

### SP-1: the use case depends on a presentation model
- **Where:** `edit_queued_entry_usecase.dart` returns `SheetMember` and takes `RowEntry`; `SheetMember` lives in `collection_sheet_cubit.dart`.
- **Problem:** the domain layer imports a presentation file. It's needed because `MemberCollectionDetailSheet` takes a `SheetMember`.
- **Options:**
  - A) move `SheetMember` to `collection/domain/entities/`
  - B) leave it
- **Recommendation:** A, as a small follow-up. It's mechanical, and no behaviour changes.

## 9. Dependencies added

None.

## 10. Strings needing BN review

All 14 new keys are first drafts: `outboxEdit` … `collectionBeingSent`, plus `outboxCannotRead` ("এই এন্ট্রির সংরক্ষিত তথ্য পড়া যাচ্ছে না…").

## 11. Follow-ups / tech debt

- SP-1 above.
- TASK-003 (member entries) and TASK-004 (loan proposals) replace the "coming soon" note.

## 12. Docs updated

- [x] `docs/feature/outbox_push.md`, `collection_sheet.md`, `owner-brief/collection.md`, `docs/feature/README.md`
- [x] `CLAUDE.md`, `AGENTS.md`, `README.md` counts (33 files / 339 tests / 289 keys)
- [ ] `docs/PROGRESS.md` / `docs/HANDOVER.md` — not present in this repo

## 13. Suggested next step

Run M01–M07 in demo mode. Then TASK-003, which builds on this.
