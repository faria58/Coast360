# TASK-002-sync-edit-queued-collections

| Item | Detail |
|---|---|
| Version | 1.0 |
| Date | 05 Oct 2026 |
| Slice | M2 — Upload queue (F-05, [docs/feature/outbox_push.md](../feature/outbox_push.md)) and Collection (F-04) |
| Depends on (must be merged) | TASK-001 (merged 05 Oct 2026) |
| Blocked by | None. Upload is still unverified against the server (API Blockers 7, 8), but this task changes only what is queued on the device. |
| Full suite | Recommended: yes — changes to outbox rows, collection records and the payload decoder. Approved: no |
| Merge into develop | after Riadul review — this changes queued cash records and the outbox |

---

## 1. Goal

On the **Sync** screen, an officer can **edit** or **delete** a collection that has not reached the server yet. That covers anything under *Waiting to upload* that is not currently sending, and anything under *Failed*.
- **Edit** opens the same collection form as the Collection tab, filled with exactly what is queued.
- **Saving** updates the queued entry in place. A failed entry goes back to *Waiting to upload*.
- **Delete** removes the entry after a confirmation, and the member shows as not collected again.

Member entries and loan proposals get **Delete** here. Their **Edit** comes in TASK-003 and TASK-004, which build on this task's framework.

## 2. Context — read before starting

- `CLAUDE.md`:
  - *Invariants*: saving never touches the network; one outbox for three types; outbox FIFO needs the `id` tiebreaker.
  - *The write side is half-built*.
- [docs/feature/outbox_push.md](../feature/outbox_push.md): queue states, idempotency keys, crash recovery.
- [docs/feature/collection_sheet.md](../feature/collection_sheet.md): the form's rules from TASK-001.
- [docs/out/TASK-001-collection-entry-redesign.md](../out/TASK-001-collection-entry-redesign.md) → §8 SP-1: `PushOutboxUsecase._decode` drops `dps`/`fdr`. **This task fixes it**, because editing must read the same queued payload.
- Code to read first:
  - `core/database/daos/collection_dao.dart`: `saveCollection`, `watchOutboxDetailed`, `OutboxEntryView`, `recoverInterrupted`
  - `core/database/daos/submission_dao.dart`
  - `features/sync/presentation/widgets/outbox_detail_sheet.dart` and `outbox_section.dart`
  - `features/collection/presentation/widgets/member_collection_detail_sheet.dart`
  - `features/collection/domain/entities/member_collection_form.dart`

## 3. Requirements covered

| ID | Requirement (short) | Covered fully / partly |
|---|---|---|
| SYNC-01 | A queued collection that is *waiting* (not sending) or *failed* can be edited from the Sync screen. | fully |
| SYNC-02 | The edit form opens with exactly what is queued: per-loan collection and rebate, DPS lines, refunds, savings. | fully |
| SYNC-03 | Saving an edit updates the entry in place. It keeps its place in the queue and its working date. A failed entry becomes waiting again. | fully |
| SYNC-04 | Any waiting or failed entry, of any type, can be deleted after a confirmation. Deleting a collection removes its daily-sheet record too. | fully |
| SYNC-05 | An entry that is sending or already uploaded can never be edited or deleted. | fully |
| SYNC-06 | Edit for member entries and loan proposals. | **not here** — TASK-003, TASK-004 |

## 4. In scope

- **Edit and Delete buttons** on the outbox detail sheet. They are shown only when the entry's status is `pending` or `failed`.
- **`CollectionPayload.fromJson`**: one decoder for a queued collection, *including* `dps` and `fdr`. `PushOutboxUsecase` switches to it, which fixes SP-1.
- **Seeding the collection form from a queued payload**, so the edit shows the officer's own per-loan amounts, rebates and DPS figures rather than re-seeding from target.
- **Guarded DAO operations**, each in one Drift transaction:
  - `CollectionDao.replaceQueuedCollection` (edit)
  - `CollectionDao.deleteQueuedCollection` (delete a collection)
  - `SubmissionDao.deleteQueued` (delete a member entry or loan proposal)

  Each re-reads the row's status inside the transaction and refuses if it is no longer `pending`/`failed`.
- **A matching guard on `CollectionDao.saveCollection`** (the Collection tab's re-save): today it deletes the prior outbox entry even when it is `inFlight`. It must refuse instead.
- EN + BN strings.

## 5. Out of scope (do not build)

- Editing member entries (TASK-003) and loan proposals (TASK-004).
- Editing or deleting `inFlight` or `synced` entries, in any form.
- Bulk edit or bulk delete. Swipe-to-delete on the list.
- Changing the upload contract, `HttpUploadPort`, or per-item response handling.
- An undo after delete.

## 6. Files

| Action | Path | Purpose |
|---|---|---|
| modify | `lib/features/collection/domain/entities/collection_payload.dart` | Add `CollectionPayload.fromJson` (inverse of `toJson`, including `dps`/`fdr`; amounts read leniently). |
| modify | `lib/features/collection/domain/usecases/push_outbox_usecase.dart` | Use `CollectionPayload.fromJson`; delete `_decode`. |
| modify | `lib/features/collection/domain/entities/member_collection_form.dart` | `MemberCollectionForm.seed(..., queued: CollectionPayload?)`: when given, every figure comes from it. |
| modify | `lib/features/collection/presentation/widgets/member_collection_detail_sheet.dart` | Accept an optional queued payload and pass it to the form. No layout change. |
| modify | `lib/core/database/daos/collection_dao.dart` | `replaceQueuedCollection`, `deleteQueuedCollection`, `inFlight` guard in `saveCollection`; an `EditOutcome` result type. |
| modify | `lib/core/database/daos/submission_dao.dart` | `deleteQueued(id)`, guarded the same way. |
| create | `lib/features/sync/domain/usecases/edit_queued_entry_usecase.dart` | Loads what the edit form needs (member, loans, term savings, decoded payload) and saves or deletes through the DAOs. No widgets. |
| modify | `lib/features/sync/presentation/widgets/outbox_detail_sheet.dart` | Edit and Delete buttons, the "may have reached the server" warning, the confirmation dialog, and the result messages. |
| modify | `lib/features/sync/presentation/cubit/sync_cubit.dart` | Expose edit and delete to the sheet, through the use case. |
| modify | `lib/config/l10n/app_en.arb`, `app_bn.arb` | §10 strings. |
| create | `test/features/sync/edit_queued_entry_test.dart` | DAO + use-case tests (T01–T11). |
| create | `test/features/sync/outbox_detail_sheet_test.dart` | Widget tests (T12–T15). |
| modify | `test/features/collection/offline_loop_test.dart` | T16: the push sends the DPS lines (SP-1). |

Stop and ask if the real list is much larger.

## 7. Data model and migration

None. No table or column changes; `schemaVersion` stays 2.

- An edit **updates the existing `outbox_entries` row in place**:
  - Changes `payload_json`, sets `status = pending`, and clears `last_error`.
  - Keeps the same `id`, `idempotency_key`, `created_at`, `working_date` and `attempts`.
- An edit **updates the existing `collection_records` row** to the new figures, keeping `outbox_id`.
- **Delete removes the rows:**
  - For a collection, the `outbox_entries` row and its `collection_records` row, in one transaction.
  - For a member entry or loan proposal, the `outbox_entries` row only.

## 8. API changes

None. No new calls.

One existing bug is fixed: the decoder that `PushOutboxUsecase` uses before uploading now keeps `dps` and `fdr`, so a queued DPS collection is no longer uploaded with `dps: []`.

## 9. Business rules and config

| Rule | Value / source | Config key |
|---|---|---|
| Editable / deletable statuses | `pending`, `failed` only | — |
| Never editable or deletable | `inFlight` (being sent now) and `synced` (server has it). The detail sheet says why. | — |
| Status re-checked at save/delete | Inside the transaction. If the row has changed to `inFlight`/`synced` meanwhile, nothing is written and the officer is told it is being sent / already uploaded. | — |
| Edit keeps the queue position | `created_at` and `id` unchanged, so FIFO order is not disturbed. | — |
| Edit keeps the working date | The entry's own `working_date`, **not** the app's current working date. An edit of yesterday's collection stays yesterday's. | — |
| Edit keeps the idempotency key | Same key. If the server ever honours keys (Blocker 7), an edit of something that did land replaces it rather than duplicating it. | — |
| "May have reached the server" | When `attempts > 0`, the edit and delete paths show a warning before proceeding: the entry was already tried and may have landed (a timed-out request, or one recovered after a crash). The officer can still continue. | — |
| Failed → waiting | Saving an edit of a `failed` entry sets it to `pending` and clears `last_error`, so the next sync tries it again. | — |
| Form rules | Exactly TASK-001's: refunds ≤ balance and ≤ 1,000 combined, Save blocked when broken, nothing-to-save disabled. | `kMaxCombinedRefund` |
| Edit seeds from the queue | Every figure comes from the queued payload: savings, refunds, each loan's collection or rebate (rebate ticked when its amount > 0), each DPS. Display figures (balance, due, target) come from the current synced data. | — |
| Member no longer in local data | If a re-sync removed the member, or the loans/DPS the payload names, editing is not offered for that entry (the officer is told why). Delete still is. | — |
| Delete of a collection | Removes the queue entry **and** the daily-sheet record, so the member shows as *not collected* on the Collection tab. | — |
| Re-save from the Collection tab | `saveCollection` must refuse (and say so) when the member's existing entry is `inFlight`. Today it deletes it, which can lose track of a request already in flight. | — |

## 10. UI and copy

Reuse: `outboxWaitingGroup`, `outboxFailedGroup`, `outboxSending`, `outboxUploadedGroup`, `actionSave`.

| Key | English | বাংলা |
|---|---|---|
| `outboxEdit` | Edit | সম্পাদনা |
| `outboxDelete` | Delete | মুছুন |
| `outboxDeleteConfirmTitle` | Delete this entry? | এই এন্ট্রি মুছবেন? [BN-REVIEW] |
| `outboxDeleteConfirmCollection` | The collection for {member} on {date} will be removed from this device and the member will show as not collected. This cannot be undone. | {date} তারিখে {member}-এর আদায় এই ডিভাইস থেকে মুছে যাবে এবং সদস্যটি অনাদায়ী দেখাবে। এটি ফেরানো যাবে না। [BN-REVIEW] |
| `outboxDeleteConfirmOther` | This entry will be removed from this device. This cannot be undone. | এই এন্ট্রি এই ডিভাইস থেকে মুছে যাবে। এটি ফেরানো যাবে না। [BN-REVIEW] |
| `outboxMayHaveReached` | This entry was already tried {count, plural, =1{once} other{{count} times}} and may have reached the server. Check with your supervisor before changing it. | এই এন্ট্রি আগে {count} বার পাঠানোর চেষ্টা হয়েছে এবং সার্ভারে পৌঁছে থাকতে পারে। পরিবর্তনের আগে সুপারভাইজারের সাথে মিলিয়ে নিন। [BN-REVIEW] |
| `outboxCannotChangeSending` | This entry is being sent right now and can't be changed. | এই এন্ট্রি এখন পাঠানো হচ্ছে, তাই পরিবর্তন করা যাবে না। [BN-REVIEW] |
| `outboxCannotChangeUploaded` | The server already has this entry, so it can't be changed here. | সার্ভারে এই এন্ট্রি ইতিমধ্যে আছে, তাই এখানে পরিবর্তন করা যাবে না। [BN-REVIEW] |
| `outboxMemberMissing` | This member is no longer in the downloaded register, so the entry can't be edited. You can still delete it. | সদস্যটি ডাউনলোড করা রেজিস্টারে আর নেই, তাই এন্ট্রি সম্পাদনা করা যাবে না। চাইলে মুছে ফেলতে পারেন। [BN-REVIEW] |
| `outboxEditSaved` | Saved. It will be sent on the next sync. | সংরক্ষিত হয়েছে। পরের সিঙ্কে পাঠানো হবে। [BN-REVIEW] |
| `outboxDeleted` | Entry deleted. | এন্ট্রি মুছে ফেলা হয়েছে। [BN-REVIEW] |
| `outboxEditLaterTask` | Editing this kind of entry is coming soon. You can delete it and enter it again. | এই ধরনের এন্ট্রি সম্পাদনা শীঘ্রই আসছে। চাইলে মুছে নতুন করে দিন। [BN-REVIEW] |
| `collectionBeingSent` | This member's collection is being sent right now. Try again in a moment. | এই সদস্যের আদায় এখন পাঠানো হচ্ছে। একটু পরে আবার চেষ্টা করুন। [BN-REVIEW] |

Screens / states:
- **Detail sheet, `pending` or `failed` collection:** Edit and Delete buttons at the bottom. When `attempts > 0`, `outboxMayHaveReached` shows above them.
- **Detail sheet, `pending` or `failed` member entry / loan proposal:** Delete, plus `outboxEditLaterTask` where the Edit button would be. TASK-003/004 replace that note.
- **Detail sheet, `inFlight`:** no buttons; `outboxCannotChangeSending`.
- **Detail sheet, `synced`:** no buttons; `outboxCannotChangeUploaded`.
- **Edit:** opens the existing `MemberCollectionDetailSheet` over the Sync screen, seeded from the queue. On Save, a snackbar shows `outboxEditSaved` and the list updates through the existing stream.
- **Delete:** a confirmation dialog. Confirming shows a snackbar `outboxDeleted`.
- **Refused at save/delete time** (the status changed meanwhile): a snackbar with `outboxCannotChangeSending` or `outboxCannotChangeUploaded`; nothing is written.
- Buttons must fit at a 2× text scale on a 320 px phone. They stack vertically if needed.

## 11. Implementation notes and constraints

- **Never touch the network** in edit or delete. Both are local DAO operations; upload happens on the next sync as usual.
- **One transaction per operation**, and the status is read *inside* it. The push loop can flip a row to `inFlight` between the sheet opening and Save; the transaction is what makes the guard real.
- `replaceQueuedCollection` must **update rows, not delete and re-insert**. Re-inserting would change the `id` and break FIFO (CLAUDE.md: the `id` tiebreaker).
- Build the replacement payload with the existing `CollectionSheetCubit.saveEntry` mapping (`RowEntry` → `CollectionPayload`). Do not copy it; extract it to a shared function if needed, so the Collection tab and the Sync edit produce identical payloads.
- `CollectionPayload.fromJson` must be lenient: numbers may come back as `int` or `double`; a missing `dps`/`fdr` means empty. Its round-trip test is what protects SP-1 from coming back.
- The form's seed-from-queue must not change TASK-001 behaviour when no payload is given. TASK-001's tests must stay green unchanged.
- `OutboxEntryView` already joins record, member and group. Reuse it to decide what the sheet shows; add an `isEditable` getter there rather than repeating the status logic in widgets.
- `submission_dao` entries are not drained by the push (no endpoint for proposals; see TASK-003 §8 for members). Deleting them is safe at any `pending`/`failed` time.
- Every date through `AppDate`; amounts through `MoneyText`/`MoneyInput`; no hard-coded colours.

## 12. Tests

Prefix every test description with `[TASK-002]`.

| ID | Type | Setup / input | Expected result |
|---|---|---|---|
| TASK-002-T01 | unit | `CollectionPayload` with 2 loans (one rebated), 2 DPS, 1 FDR → `toJson` → `fromJson` | equal to the original, field for field |
| TASK-002-T02 | unit | `fromJson` with numbers as `int`, and with `dps`/`fdr` missing | parses; missing lists empty |
| TASK-002-T03 | unit | `MemberCollectionForm.seed(queued: …)` with a rebated loan, a collected loan, DPS 200, refunds 300/0 | each figure equals the payload; the rebated loan has `rebateChecked`; Cash In/Out match |
| TASK-002-T04 | integration | `pending` collection → `replaceQueuedCollection` with new figures | the same outbox `id`, key, `created_at` and `working_date`; new payload; the record updated; still FIFO-first |
| TASK-002-T05 | integration | `failed` collection with `last_error` → edit | `status = pending`, `last_error` null |
| TASK-002-T06 | integration | entry flipped to `inFlight` before `replaceQueuedCollection` | refused with a sending outcome; payload and record unchanged |
| TASK-002-T07 | integration | `synced` entry → edit and delete | both refused with an uploaded outcome; nothing changed |
| TASK-002-T08 | integration | `deleteQueuedCollection` on a `pending` entry | the outbox row and the collection record both gone; `watchGroupCollections` no longer has the member |
| TASK-002-T09 | integration | `SubmissionDao.deleteQueued` on a `pending` loan proposal; then on an `inFlight` one | the first is deleted; the second is refused |
| TASK-002-T10 | integration | `saveCollection` (Collection tab re-save) while the member's entry is `inFlight` | refused; the in-flight row is untouched |
| TASK-002-T11 | integration | use case: the member is missing from local data | load reports member-missing; delete still works |
| TASK-002-T12 | widget | detail sheet for `pending` / `failed` / `inFlight` / `synced` collections | buttons shown only for the first two; the right message for the others |
| TASK-002-T13 | widget | detail sheet, `attempts = 2` | the `outboxMayHaveReached` warning is shown |
| TASK-002-T14 | widget | Delete → Cancel, then Delete → confirm | Cancel changes nothing; confirm removes the entry and shows a snackbar |
| TASK-002-T15 | widget | detail sheet at 320 px, 2× text, real insets (`tester.view.padding`) | no overflow |
| TASK-002-T16 | integration | queue a collection with a DPS line → push through the mock port | the uploaded payload contains the DPS line (SP-1 fixed) |

Run:
```bash
flutter test --plain-name "[TASK-002]"
```

## 13. Manual checks (for Riadul)

Run in demo mode (`main (demo)`, sign in 4899 / 1234) and sync register 1 first.

| ID | Steps | Expected |
|---|---|---|
| TASK-002-M01 | Turn on airplane mode. Collect member 00284 (has DPS) with a loan rebate and a refund. Open Sync and tap the entry. | Edit and Delete are shown. |
| TASK-002-M02 | Edit. | The form shows exactly what was entered: the rebate ticked with its amount, the DPS figure, the refund. |
| TASK-002-M03 | Change the loan amount and Save. | The snackbar shows; the row's amount updates; the entry is still in the same place in the list. On the Collection tab, the member's amount matches. |
| TASK-002-M04 | Delete another waiting collection and confirm. | It disappears from Sync; on the Collection tab that member shows as not collected. |
| TASK-002-M05 | Turn airplane mode off and sync. Tap an *Uploaded* entry. | No buttons; "The server already has this entry". |
| TASK-002-M06 | Make a loan proposal (it stays waiting). Tap it on Sync. | Delete is shown, with the "Editing this kind of entry is coming soon" note. |
| TASK-002-M07 | Repeat M01–M03 in Bangla at 200% font size. | Nothing overflows; amounts are in Latin digits. |

## 14. Regression scope

- TASK-001 (files: `member_collection_form.dart`, `member_collection_detail_sheet.dart`, `collection_payload.dart`, `collection_dao.dart`) → also run `--plain-name "[TASK-001]"`.
- `offline_loop_test.dart`, `submissions_test.dart`, `outbox_view_test.dart`, `resync_preserves_work_test.dart`.
- Full suite recommended: **yes** — queued cash records and the upload decoder change.

## 15. Definition of done

- [ ] All tests in §12 pass; regression tests in §14 pass.
- [ ] `flutter analyze` clean (`ruff`/`mypy` not applicable — no backend in this repo).
- [ ] No brand-vocabulary script in this repo: no hard-coded colours; `branding_test.dart` passes.
- [ ] No hard-coded user-facing strings; EN + BN added; `flutter gen-l10n`; `untranslated_bn.txt` is `{}`.
- [ ] Test and l10n-key counts updated in `CLAUDE.md`, `AGENTS.md`, `README.md`, `docs/feature/README.md`.
- [ ] Report written: `docs/out/TASK-002-sync-edit-queued-collections.md` from `docs/template/TASK_OUT.md`.
- [ ] Committed on `task/TASK-002-sync-edit-queued-collections` with `TASK-002:` messages. **Commit and push only with Riadul's go-ahead.**
- [ ] PR against `develop` opened as a **draft** for Riadul's review; not merged by Claude Code.

## 16. Docs to update

- [ ] `docs/feature/outbox_push.md`: the edit and delete rules (§9), the status guard, the in-place update, SP-1 fixed.
- [ ] `docs/feature/collection_sheet.md`: the form can be seeded from a queued payload; the re-save is refused while sending.
- [ ] `docs/feature/owner-brief/collection.md`: a short "Changing or cancelling a collection before it is sent" section.
- [ ] `docs/PROGRESS.md` / `docs/HANDOVER.md`: not present in this repo.

## 17. Change log

| Version | Date | Change |
|---|---|---|
| 1.0 | 05 Oct 2026 | Initial. Scope from Riadul: all three entry types editable (split into TASK-002/003/004), delete with confirmation, failed entries editable and re-queued. |
