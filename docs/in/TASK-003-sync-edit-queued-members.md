# TASK-003-sync-edit-queued-members

| Item | Detail |
|---|---|
| Version | 1.0 |
| Date | 05 Oct 2026 |
| Slice | M2 — Member entry (F-06, [docs/feature/member_entry.md](../feature/member_entry.md)) and Upload queue (F-05) |
| Depends on (must be merged) | TASK-002 |
| Blocked by | None. Spec problem raised in §8 (queued members are never sent automatically). |
| Full suite | Recommended: yes — member submission path and outbox rows change. Approved: no |
| Merge into develop | after Riadul review — writes to the live member API and changes outbox rows |

---

## 1. Goal

On the Sync screen, a **New member** entry that is waiting or failed can be **edited**:
- Tapping Edit opens the normal member form, filled with what was queued.
- Saving tries to register the member with the server straight away, exactly as a new entry does.
- If the server accepts, the queued entry is removed.
- If there is still no connection, the queued entry is updated in place.
- If the server rejects it, the form stays open with the server's reason.

## 2. Context — read before starting

- `CLAUDE.md` → *Member entry falls back to the outbox only on a retryable failure*; *The member endpoints take multipart FormData with PascalCase field names*.
- [docs/feature/member_entry.md](../feature/member_entry.md).
- [docs/in/TASK-002-sync-edit-queued-collections.md](TASK-002-sync-edit-queued-collections.md) — the framework this builds on (status guards, Edit/Delete on the detail sheet, `EditOutcome`).
- Code:
  - `features/member_entry/domain/usecases/submit_member_usecase.dart`
  - `features/member_entry/domain/entities/member_form.dart` (`MemberFormValues`)
  - `features/member_entry/domain/entities/member_entry_payload.dart` (`toJson`, which is what the queue stores)
  - `member_validation.dart` (note `lookupsLoaded`)
  - `fetch_member_lookups_usecase.dart`
  - `presentation/screens/member_entry_screen.dart`
  - `core/database/daos/submission_dao.dart`

## 3. Requirements covered

| ID | Requirement (short) | Covered fully / partly |
|---|---|---|
| SYNC-06a | A queued new-member entry (waiting or failed) can be edited from the Sync screen. | fully |
| SYNC-06b | The member form opens filled with every queued value. | fully, except photos whose files are gone (§9) |
| SYNC-06c | Saving the edit submits to the server like a new entry; the queue entry is removed on success, updated in place on a retryable failure, and the form stays open on a rejection. | fully |

## 4. In scope

- `MemberFormValues.fromPayload(json, {lookups, groups})` — the inverse of `MemberEntryPayload.toJson`.
- `MemberEntryScreen` opens in **edit mode** when given a queued outbox id. Routing: an `outboxId` query parameter on the existing root route.
- `SubmitMemberUsecase` accepts an optional queued `outboxId`:
  - on success → `SubmissionDao.deleteQueued(outboxId)`
  - on a retryable failure → `SubmissionDao.replaceQueuedPayload(outboxId, payload)` (new, guarded like TASK-002), never a second `enqueue`
  - on a rejection → nothing written
- The Sync detail sheet's Edit button for member entries (replacing TASK-002's "coming soon" note).
- EN + BN strings.

## 5. Out of scope (do not build)

- **Automatically sending queued members on sync** (the drain). See §8 SP-1; it is a separate task.
- Offline caching of the dropdown lookups.
- Editing a member that the server already created.
- Loan proposals (TASK-004).

## 6. Files

| Action | Path | Purpose |
|---|---|---|
| modify | `lib/features/member_entry/domain/entities/member_form.dart` | `MemberFormValues.fromPayload` |
| modify | `lib/features/member_entry/domain/usecases/submit_member_usecase.dart` | the `outboxId` path (delete / replace in place / leave) |
| modify | `lib/core/database/daos/submission_dao.dart` | `replaceQueuedPayload(id, payload)`, status-guarded in a transaction |
| modify | `lib/features/member_entry/presentation/screens/member_entry_screen.dart` | edit mode: seed from the queue, title, save path |
| modify | `lib/config/router/router.dart` | `outboxId` query parameter on the member-entry route |
| modify | `lib/features/sync/presentation/widgets/outbox_detail_sheet.dart` | Edit button for member entries |
| modify | `lib/config/l10n/app_en.arb`, `app_bn.arb` | §10 |
| create | `test/features/member_entry/member_form_from_payload_test.dart` | T01–T04 |
| modify | `test/features/member_entry/submit_member_usecase_test.dart` | T05–T08 |
| create | `test/features/member_entry/member_entry_edit_mode_test.dart` | T09–T10 (widget) |

## 7. Data model and migration

None. Edits update the existing `outbox_entries` row in place: the same `id`, `idempotency_key`, `created_at` and `working_date`; status set to `pending`; `last_error` cleared. These are the TASK-002 rules.

## 8. API changes

No new endpoints. Saving an edit calls the existing `member/checker` → `member/Create`, exactly as a new entry does. In debug and demo mode this goes wherever the member client goes. Demo mode answers it locally.

### SP-1: queued members are never sent automatically
- **Where:** `CollectionDao.pendingEntries` filters on `OutboxType.collection`, and `SubmissionDao`'s comment still says member entry has "no endpoint at all".
- **Problem:** member entry has been live since `member/checker` and `member/Create` were integrated. Nothing drains a queued member: it waits forever unless the officer opens and saves it. This task gives a manual route, but not an automatic one.
- **Options:**
  - **A)** A follow-up task adds a member drain to the sync, using `SubmitMemberUsecase` per entry.
  - **B)** Leave it manual.
- **Recommendation:** A, as TASK-005. The rejection handling must park the entry `failed` with the server's message, not retry it forever.

## 9. Business rules and config

| Rule | Value / source |
|---|---|
| Editable statuses | `pending`, `failed` (TASK-002). `inFlight`/`synced` never. |
| Working date | The entry's own `working_date` is used as the payload's `transactionDate`/`admissionDate`, not today's. |
| Lookups need a connection | If `getAllDropDownData` fails (offline), the form still opens: every text and date field is editable. Lookup-backed fields (group, occupation, authorized person, reference member, location chain) **keep their queued ids** and show "Kept — connect to change". Validation runs with `lookupsLoaded: false`, as it already supports. |
| Photos | A queued photo is a local file path. If the file still exists, it is shown and re-sent. If it is gone (the OS cleared it), the field is empty and a notice says so. Saving without it is allowed unless a rule requires it. |
| Codes, not labels | Gender and marital status are restored from their API codes (`M`/`F`/`O`; `M`/`S`/`W`/`D`/`O`), never from translated labels. This is an existing CLAUDE.md rule. |
| Save outcome | Server accepts → queue entry deleted, success message. Retryable failure → queue entry updated in place, "Saved — will be sent later". Rejection → form stays open with the server's wording; the queue is unchanged. |
| Status re-check | `replaceQueuedPayload` / `deleteQueued` re-read the status in their transaction. If the row is no longer `pending`/`failed`, they refuse. |

## 10. UI and copy

| Key | English | বাংলা |
|---|---|---|
| `memberEditQueuedTitle` | Edit queued member | অপেক্ষমাণ সদস্য সম্পাদনা [BN-REVIEW] |
| `memberLookupKept` | Kept — connect to change | অপরিবর্তিত — বদলাতে ইন্টারনেট সংযোগ দিন [BN-REVIEW] |
| `memberPhotoMissing` | The saved photo is no longer on this device. Take it again if needed. | সংরক্ষিত ছবিটি আর এই ডিভাইসে নেই। প্রয়োজনে আবার তুলুন। [BN-REVIEW] |
| `memberQueuedUpdated` | Saved. It will be sent when there is a connection. | সংরক্ষিত হয়েছে। সংযোগ পেলে পাঠানো হবে। [BN-REVIEW] |

Reuse the existing created / rejected messages for the other two outcomes.

Screens: the member form's app bar shows `memberEditQueuedTitle` in edit mode. Otherwise it is the same multi-step form.

## 11. Implementation notes and constraints

- `fromPayload` must be the exact inverse of `toJson`. Write the round-trip test first: `toJson(fromPayload(json)) == json` for a fully filled payload.
- Do not reintroduce a second `enqueue` for an edit: a retryable failure updates the existing row. Two rows for one member would submit twice once a drain exists.
- Keep all decisions in `domain/` (as `SubmitMemberUsecase` already does), testable without a widget.
- The member form is a fixed-step layout with text: any new notice must pass a 2× text-scale test with `tester.view.padding` (CLAUDE.md, *Fixed-height layouts*).

## 12. Tests

Prefix every test description with `[TASK-003]`.

| ID | Type | Setup / input | Expected result |
|---|---|---|---|
| TASK-003-T01 | unit | a fully filled payload → `fromPayload` → `toJson` | identical JSON |
| TASK-003-T02 | unit | a payload with gender `F`, marital status `W` | the enum values restored from codes |
| TASK-003-T03 | unit | a photo path that does not exist | that file field is empty; a missing-photo flag is set |
| TASK-003-T04 | unit | `fromPayload` with lookups not loaded | the lookup ids are kept; validation passes with `lookupsLoaded: false` |
| TASK-003-T05 | unit | edit save, server accepts | `deleteQueued(outboxId)` called; no enqueue |
| TASK-003-T06 | unit | edit save, offline | `replaceQueuedPayload` called; no new row; status `pending` |
| TASK-003-T07 | unit | edit save, duplicate rejection | nothing written; the rejection message returned |
| TASK-003-T08 | integration | `replaceQueuedPayload` on an `inFlight` row | refused; the row unchanged |
| TASK-003-T09 | widget | open the member form with `outboxId` | the edit title; the queued name shown in the name field |
| TASK-003-T10 | widget | edit mode, offline lookups, 320 px, 2× text, real insets | the "Kept" notices shown; no overflow |

## 13. Manual checks (for Riadul)

In demo mode:

| ID | Steps | Expected |
|---|---|---|
| TASK-003-M01 | Turn on airplane mode. Add a new member and save (it is queued). On Sync, tap it and press Edit. | The member form opens with every field filled. Location and group fields show "Kept — connect to change". |
| TASK-003-M02 | Change the phone number and Save while still offline. | "Saved. It will be sent when there is a connection." Still one entry on Sync, in the same place. |
| TASK-003-M03 | Turn airplane mode off. Edit it again and Save. | "Member created"; the entry leaves the queue. |
| TASK-003-M04 | Queue a member named "Duplicate Test" offline. Go online, then Edit and Save. | The form stays open with the duplicate message; the entry is still queued. |

## 14. Regression scope

- TASK-002 → `--plain-name "[TASK-002]"`.
- `test/features/member_entry/*` (the whole member-entry folder) and `submissions_test.dart`.
- Full suite recommended: **yes**.

## 15. Definition of done

- [ ] All tests in §12 pass; regression tests in §14 pass.
- [ ] `flutter analyze` clean.
- [ ] No hard-coded strings or colours; EN + BN; `untranslated_bn.txt` is `{}`.
- [ ] Counts updated in `CLAUDE.md`, `AGENTS.md`, `README.md`, `docs/feature/README.md`.
- [ ] Report: `docs/out/TASK-003-sync-edit-queued-members.md`.
- [ ] Branch `task/TASK-003-sync-edit-queued-members`, `TASK-003:` messages. **Commit and push only with Riadul's go-ahead.** Draft PR for review.

## 16. Docs to update

- [ ] `docs/feature/member_entry.md`: edit mode; the save outcomes for a queued entry.
- [ ] `docs/feature/outbox_push.md`: member entries are now editable; SP-1 (the drain) is still open.
- [ ] Fix the stale comment in `submission_dao.dart` that says member entry has no endpoint.

## 17. Change log

| Version | Date | Change |
|---|---|---|
| 1.0 | 05 Oct 2026 | Initial, split from the Sync edit request (see TASK-002 §17). |
