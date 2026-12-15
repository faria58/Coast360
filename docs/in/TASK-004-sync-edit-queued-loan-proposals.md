# TASK-004-sync-edit-queued-loan-proposals

| Item | Detail |
|---|---|
| Version | 1.0 |
| Date | 05 Oct 2026 |
| Slice | M2 — Loan proposal (F-07, [docs/feature/loan_proposal.md](../feature/loan_proposal.md)) and Upload queue (F-05) |
| Depends on (must be merged) | TASK-002 |
| Blocked by | None. Loan proposal has no server endpoint (API Blocker 2), so proposals stay queued either way. |
| Full suite | Recommended: no — local-only change to one entry type; run §14. Approved: no |
| Merge into develop | after Riadul review — changes outbox rows |

---

## 1. Goal

On the Sync screen, a **Loan proposal** entry that is waiting or failed can be **edited**. Tapping Edit opens the loan proposal form filled with what was queued: group, member, loan component, purpose, amount, employment, guarantors and notes. Saving updates the queued entry in place. There is no endpoint yet, so nothing is sent; it stays queued.

## 2. Context — read before starting

- [docs/feature/loan_proposal.md](../feature/loan_proposal.md).
- [docs/in/TASK-002-sync-edit-queued-collections.md](TASK-002-sync-edit-queued-collections.md) — the framework (status guards, detail-sheet buttons).
- Code:
  - `features/loan_proposal/presentation/cubit/loan_proposal_cubit.dart` (`submit` builds the queued map: `groupId`, `memberId`, `memberCode`, `componentId`, `purposeId`, `proposedAmount`, `employment`, `guarantors`, `notes`)
  - `presentation/screens/loan_proposal_screen.dart`
  - `core/database/daos/submission_dao.dart`

## 3. Requirements covered

| ID | Requirement (short) | Covered fully / partly |
|---|---|---|
| SYNC-06d | A queued loan proposal (waiting or failed) can be edited from the Sync screen. | fully |
| SYNC-06e | The form opens with every queued value; saving updates the same queue entry. | fully |

## 4. In scope

- Move the queued-map building out of `LoanProposalCubit.submit` into a pure `LoanProposalPayload` class with `toJson` and `fromJson`. Nothing else in this feature has a domain layer; this is the first piece.
- `LoanProposalCubit.loadQueued(outboxId)`: decode the payload, then select the group, member, component and purpose from local data; prefill amount, employment, guarantors and notes.
- `submit` in edit mode → `SubmissionDao.replaceQueuedPayload(outboxId, …)`. This is TASK-003's guarded method; if TASK-003 is not merged yet, add it here.
- Routing: an `outboxId` query parameter on the loan-proposal root route.
- The Sync detail sheet's Edit button for loan proposals.
- EN + BN strings.

## 5. Out of scope (do not build)

- Sending proposals anywhere (no endpoint).
- Changing the proposal form's fields or rules.
- Member entries (TASK-003).

## 6. Files

| Action | Path | Purpose |
|---|---|---|
| create | `lib/features/loan_proposal/domain/entities/loan_proposal_payload.dart` | `toJson` / `fromJson`, the single definition of the queued shape |
| modify | `lib/features/loan_proposal/presentation/cubit/loan_proposal_cubit.dart` | uses the payload class; `loadQueued`; edit-mode submit |
| modify | `lib/features/loan_proposal/presentation/screens/loan_proposal_screen.dart` | edit mode: title, prefilled fields |
| modify | `lib/config/router/router.dart` | `outboxId` query parameter |
| modify | `lib/core/database/daos/submission_dao.dart` | `replaceQueuedPayload` (only if TASK-003 has not added it) |
| modify | `lib/features/sync/presentation/widgets/outbox_detail_sheet.dart` | Edit button for loan proposals |
| modify | `lib/config/l10n/app_en.arb`, `app_bn.arb` | §10 |
| create | `test/features/loan_proposal/loan_proposal_payload_test.dart` | T01–T02 |
| create | `test/features/loan_proposal/loan_proposal_edit_test.dart` | T03–T07 |

## 7. Data model and migration

None. Same in-place update rules as TASK-002 §7.

## 8. API changes

None.

## 9. Business rules and config

| Rule | Value / source |
|---|---|
| Editable statuses | `pending`, `failed` (TASK-002). |
| Working date | The entry's own `working_date`; not changed by an edit. |
| Missing local data | If a re-sync removed the member, component or purpose the proposal names, the form opens with that field empty and a notice. The officer must pick again before saving. The other values are kept. |
| Member change | The member may be changed in edit mode. The proposal then belongs to the newly chosen member; the queue entry is still the same row. |
| Form rules | Unchanged: amount within the component's min/max limits, plus the existing guarantor/employment rules. |
| Status re-check | `replaceQueuedPayload` refuses if the row is no longer `pending`/`failed`. |

## 10. UI and copy

| Key | English | বাংলা |
|---|---|---|
| `loanEditQueuedTitle` | Edit queued proposal | অপেক্ষমাণ প্রস্তাব সম্পাদনা [BN-REVIEW] |
| `loanQueuedItemMissing` | {item} is no longer in the downloaded data. Please choose again. | {item} আর ডাউনলোড করা তথ্যে নেই। আবার বেছে নিন। [BN-REVIEW] |
| `loanQueuedUpdated` | Proposal updated. It stays saved on this device. | প্রস্তাব হালনাগাদ হয়েছে। এটি এই ডিভাইসে সংরক্ষিত থাকবে। [BN-REVIEW] |

## 11. Implementation notes and constraints

- `LoanProposalPayload.toJson` must produce **byte-for-byte the same keys** as today's map. Entries already queued on officers' phones must still decode. The round-trip test with today's exact map is the guard.
- `fromJson` is lenient: ids may be `int` or `String`; `notes` and `guarantors` may be missing.
- Keep the new domain class free of Flutter imports.

## 12. Tests

Prefix every test description with `[TASK-004]`.

| ID | Type | Setup / input | Expected result |
|---|---|---|---|
| TASK-004-T01 | unit | today's exact queued map → `fromJson` → `toJson` | identical map |
| TASK-004-T02 | unit | `fromJson` with string ids and no notes | parses |
| TASK-004-T03 | unit (cubit, in-memory DB) | `loadQueued` | group, member, component and purpose selected; amount, guarantors and notes prefilled |
| TASK-004-T04 | unit | `loadQueued` when the component is no longer stored | component empty; missing-item flag set |
| TASK-004-T05 | integration | edit-mode submit | the same outbox `id`, `created_at` and `working_date`; new payload; still one row |
| TASK-004-T06 | integration | edit-mode submit after the row became `synced` | refused; unchanged |
| TASK-004-T07 | widget | the proposal screen in edit mode at 320 px, 2× text, real insets | edit title; prefilled amount; no overflow |

## 13. Manual checks (for Riadul)

| ID | Steps | Expected |
|---|---|---|
| TASK-004-M01 | Demo mode: make a loan proposal. On Sync, tap it and press Edit. | The form opens with every value filled. |
| TASK-004-M02 | Change the amount and Save. | "Proposal updated"; still one entry on Sync, same place, new amount in its details. |
| TASK-004-M03 | Enter an amount outside the component's limits. | The existing validation blocks Save. |

## 14. Regression scope

- TASK-002 → `--plain-name "[TASK-002]"`.
- `submissions_test.dart` and any loan-proposal tests.
- Full suite recommended: no — this changes only how one queued entry type is built and edited.

## 15. Definition of done

- [ ] All tests in §12 pass; regression tests in §14 pass.
- [ ] `flutter analyze` clean.
- [ ] No hard-coded strings or colours; EN + BN; `untranslated_bn.txt` is `{}`.
- [ ] Counts updated in `CLAUDE.md`, `AGENTS.md`, `README.md`, `docs/feature/README.md`.
- [ ] Report: `docs/out/TASK-004-sync-edit-queued-loan-proposals.md`.
- [ ] Branch `task/TASK-004-sync-edit-queued-loan-proposals`, `TASK-004:` messages. **Commit and push only with Riadul's go-ahead.** Draft PR for review.

## 16. Docs to update

- [ ] `docs/feature/loan_proposal.md`: edit mode; the payload class as the single definition of the queued shape.
- [ ] `docs/feature/outbox_push.md`: all three entry types are now editable.

## 17. Change log

| Version | Date | Change |
|---|---|---|
| 1.0 | 05 Oct 2026 | Initial, split from the Sync edit request (see TASK-002 §17). |
