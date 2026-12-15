# TASK-003 Report — sync-edit-queued-members

| Item | Detail |
|---|---|
| Task file | docs/in/TASK-003-sync-edit-queued-members.md |
| Task version implemented | 1.0 |
| Date | 06 Oct 2026 |
| Branch | task/TASK-002-sync-edit-queued-collections (to be split: see §7) |
| Commits | not yet — awaiting Riadul's go-ahead |
| Merged into `develop` | no — review required (member submission path, outbox rows) |
| Outcome | **Done** |

---

## 1. Summary

On the Sync screen, a queued **new member** (waiting or failed) now has **Edit**. It opens the full member form, filled with what was queued.
- **Saving runs the normal checker → create flow.** If the server accepts, the queued entry is removed. If it's still offline, the entry is updated in place, never queued twice. If the server rejects it, the form stays open with the server's reason.
- **Offline,** lookup ids are kept and read "Kept — connect to change". Location names are recovered from the address line, so they still show.
- **Photos** whose files the device has cleared are dropped, with a notice.
- **The admission date stays the entry's own working date.**

## 2. Files changed

| Action | Path | Note |
|---|---|---|
| modified | `lib/features/member_entry/domain/entities/member_form.dart` | `MemberFormValues.fromPayload` + `QueuedMemberForm` |
| modified | `lib/features/member_entry/domain/usecases/submit_member_usecase.dart` | `submitJson(payload, memberName, outboxId)`; `call` delegates; `MemberQueueChangeRefused` |
| modified | `lib/core/database/daos/submission_dao.dart` | `queuedById`, `replaceQueuedPayload` (guarded, in place); stale class comment fixed |
| modified | `lib/features/member_entry/presentation/screens/member_entry_screen.dart` | edit mode (load, seed, title, working date); **submit now goes through `SubmitMemberUsecase`** (§7) |
| modified | `lib/config/router/router.dart` | `?outboxId=` on the member-entry route |
| modified | `lib/features/sync/presentation/widgets/outbox_detail_sheet.dart` | Edit for member entries |
| modified | `lib/config/l10n/*` | 4 strings |
| created | `test/features/member_entry/member_form_from_payload_test.dart` | T01–T04 + 2 extra |
| modified | `test/features/member_entry/submit_member_usecase_test.dart` | T05–T08 |
| created | `test/features/member_entry/member_entry_edit_mode_test.dart` | T09, T10 (1.0× and 2.0×) |
| modified | `test/features/sync/outbox_detail_sheet_test.dart` | member entries show Edit |
| modified | `docs/feature/member_entry.md`, `outbox_push.md`, `owner-brief/collection.md`, `README.md`; counts in `CLAUDE.md`, `AGENTS.md`, `README.md` | |

## 3. Database

None.

## 4. API changes

None. An edit calls the existing `member/checker` → `member/Create`.

## 5. Tests

| Run | Command | Result |
|---|---|---|
| This task | `flutter test --plain-name "[TASK-003]"` | 11 passed |
| Regression | `[TASK-001]` 20, `[TASK-002]` 21, whole `test/features/member_entry/` folder | all passed |
| Lint | `flutter analyze` | No issues |
| Full suite | `flutter test` | **353 passed** (339 after TASK-002; 316 before both) |

| Test id | Status | Note |
|---|---|---|
| T01–T10 | pass | T01 is a full round trip, with lookups loaded and also without |

Extra tests:
- location names survive offline
- a group no longer downloaded keeps its id
- the sheet shows Edit for member entries

## 6. Manual checks

| ID | Done by | Steps |
|---|---|---|
| TASK-003-M01…M04 | Riadul (pending) | As in the task file, in demo mode |

## 7. Deviations from the task

- **The screen didn't use the domain layer the task assumed.** `MemberEntryScreen` had its own copy of the checker → create → queue logic, and never called `SubmitMemberUsecase`, even though commit `3e80401` added that use case with tests. The task's design (the `outboxId` path in `SubmitMemberUsecase`) wouldn't have reached the screen. So the screen's submit now calls `SubmitMemberUsecase.submitJson` for **both** new and edited members. For a new member the behaviour is identical (same order, same queueing, same working date); the duplicate copy in the screen is gone.
- **The screen still builds its payload itself** (`_buildMemberPayload`), separate from `MemberEntryPayload`. The two produce the same keys, but they are two copies. Moving the screen onto `MemberFormValues` entirely is a larger refactor of a 1,900-line screen. It's left as a follow-up (§11).
- **Location names are recovered offline.** The task expected locations to show "Kept"; the address line made the real names recoverable.
- **The editing route** uses `GoRouter.pushNamed` from the Sync sheet. The sheet's widget tests check that the button is there; they don't navigate.
- **Branch:** TASK-002 and TASK-003 were built in one working tree. A snapshot of TASK-002 was taken before TASK-003 began, so the two can still be committed separately (TASK-002 first, then TASK-003 on top).

## 8. Spec problems found

### SP-1 (unchanged from the task): queued members are never sent automatically
Still open. Recommend TASK-005: drain member entries through `SubmitMemberUsecase` during sync, and park a rejection as `failed` with the server's message.

### SP-2: two payload builders for one member
- **Where:** `member_entry_screen.dart` `_buildMemberPayload` vs `MemberEntryPayload.toJson`.
- **Problem:** they must stay identical by hand. `fromPayload` is tested against `MemberEntryPayload`, and the screen's builder is assumed to match.
- **Recommendation:** migrate the screen to `MemberFormValues` → `MemberEntryPayload.fromForm`, so there is one builder.

## 9. Dependencies added

None.

## 10. Strings needing BN review

`memberEditQueuedTitle`, `memberLookupKept`, `memberPhotoMissing`, `memberQueuedUpdated`, all first drafts.

## 11. Follow-ups / tech debt

- SP-1 and SP-2 above.
- TASK-004 (loan proposals).

## 12. Docs updated

- [x] `docs/feature/member_entry.md`, `outbox_push.md`, `owner-brief/collection.md`, `docs/feature/README.md`
- [x] `CLAUDE.md`, `AGENTS.md`, `README.md` counts (35 files / 353 tests / 293 keys)
- [x] stale comment in `submission_dao.dart`

## 13. Suggested next step

Run M01–M04 in demo mode, then decide on SP-1 (the automatic member drain).
