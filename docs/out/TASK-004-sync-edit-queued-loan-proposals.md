# TASK-004 Report — sync-edit-queued-loan-proposals

| Item | Detail |
|---|---|
| Task file | docs/in/TASK-004-sync-edit-queued-loan-proposals.md |
| Task version implemented | 1.0 |
| Date | 06 Oct 2026 |
| Branch | task/TASK-002-sync-edit-queued-collections (with TASK-002 and TASK-003; separable from snapshots) |
| Commits | not yet — awaiting Riadul's go-ahead |
| Merged into `develop` | no — review required (outbox rows) |
| Outcome | **Done** |

---

## 1. Summary

A queued **loan proposal** (waiting or failed) can now be **edited** from the Sync screen:
- **Edit** opens the loan proposal form with group, member, component and purpose re-selected, and amount, employment counts and notes filled in.
- **Saving** replaces the same queue entry in place.
- **Missing choices:** if a re-sync removed a choice, the form says so and the officer picks it again.

All three queued entry types are now editable, so the "coming soon" note is gone from the Sync sheet.

## 2. Files changed

| Action | Path | Note |
|---|---|---|
| created | `lib/features/loan_proposal/domain/entities/loan_proposal_payload.dart` | the queued shape: `toJson` with today's exact keys, and a lenient `fromJson` |
| modified | `lib/features/loan_proposal/presentation/cubit/loan_proposal_cubit.dart` | `loadQueued`; `submit` returns `EditOutcome`, replaces in edit mode; `ProposalItem`; state gains `outboxId` / `queued` / `missing` |
| modified | `lib/features/loan_proposal/presentation/screens/loan_proposal_screen.dart` | `outboxId`; edit title; pre-fill; missing-choice notice; outcome messages; `_Row` overflow fix (§7) |
| modified | `lib/config/router/router.dart` | `?outboxId=` on the loan-proposal route |
| modified | `lib/features/sync/presentation/widgets/outbox_detail_sheet.dart` | one Edit for all three types; "coming soon" note removed |
| modified | `lib/config/l10n/*` | +3 strings; `outboxEditLaterTask` removed (no longer used) |
| created | `test/features/loan_proposal/loan_proposal_edit_test.dart` | T01–T07 (T07 at 1.0× and 2.0×) + 1 extra |
| modified | `test/features/sync/outbox_detail_sheet_test.dart` | loan proposals now show Edit |
| modified | `docs/feature/loan_proposal.md`, `outbox_push.md`, `owner-brief/collection.md`, `README.md`; counts in `CLAUDE.md`, `AGENTS.md`, `README.md` | |

## 3. Database

None.

## 4. API changes

None. There is no proposal endpoint.

## 5. Tests

| Run | Command | Result |
|---|---|---|
| This task | `flutter test --plain-name "[TASK-004]"` | 9 passed |
| Regression | `[TASK-001]` 20, `[TASK-002]` 21, `[TASK-003]` 12 | all passed |
| Lint | `flutter analyze` | No issues |
| Full suite | `flutter test` | **362 passed** (353 after TASK-003) |

Extra test: a brand-new proposal still queues with exactly the old keys.

## 6. Manual checks

| ID | Done by | Steps |
|---|---|---|
| TASK-004-M01…M03 | Riadul (pending) | As in the task file, in demo mode |

## 7. Deviations from the task

- **`LoanProposalCubit.submit` now returns `EditOutcome`** instead of `void`, so the screen can report a refused edit.
- **`_Row` overflow fixed. This bug predates the task.** T07 at 2× text on a 320 px phone found the member summary's label and figure row overflowing. Like the Sync sheet's amount row (TASK-002), it's now a `Wrap`.
- **`outboxEditLaterTask` removed** from both language files, since every entry type is now editable. 295 keys.

## 8. Spec problems found

None new. TASK-003's SP-1 (queued members never sent automatically) is still open.

## 9. Dependencies added

None.

## 10. Strings needing BN review

`loanEditQueuedTitle`, `loanQueuedItemMissing`, `loanQueuedUpdated`, all first drafts.

## 11. Follow-ups / tech debt

- TASK-005: send queued members automatically during sync (TASK-003 SP-1).
- TASK-003 SP-2: make the member screen build its payload through the domain layer.
- TASK-002 SP-1: move `SheetMember` into the collection domain.

## 12. Docs updated

- [x] `docs/feature/loan_proposal.md`, `outbox_push.md`, `owner-brief/collection.md`, `docs/feature/README.md`
- [x] Counts: 36 files / 362 tests / 295 keys

## 13. Suggested next step

Run the manual checks for TASK-002 to TASK-004 in demo mode. Then commit them as three commits, from the saved snapshots.
