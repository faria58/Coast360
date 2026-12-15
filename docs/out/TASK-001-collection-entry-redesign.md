# TASK-001 Report — collection-entry-redesign

| Item | Detail |
|---|---|
| Task file | docs/in/TASK-001-collection-entry-redesign.md |
| Task version implemented | 1.0 |
| Date | 05 Oct 2026 |
| Branch | task/TASK-001-collection-entry-redesign |
| Commits | 457104a (implementation), faed642 (docs and counts), plus this report |
| Merged into `develop` | no — review required (payment logic); opened as a draft PR |
| Outcome | **Done** |

---

## Run 2 — fixes after checking the vendor samples (05 Oct 2026)

Triggered by comparing `docs/sample/{login,offline-data,collection}.md` against the app and the captured live export. Port 802 was down (IIS *500.30 — ASP.NET Core app failed to start*) throughout, so nothing new could be fetched.

**Fixed**

| Problem | Evidence | Fix |
|---|---|---|
| Savings `compulsoryAmount` / `voluntaryAmount` were treated as an amount to collect. They are **balances**. | Spec comments `//10000` and `//500`. In the live export (417 members) `compulsoryAmount` has a median of 7,300 and a max of 110,787. | The form's savings Coll. now starts blank (a collected member still re-seeds from the saved record). `SheetMember.totalDue` (the list's "Due") counts loans only. The balance still caps refunds. |
| A DPS was only recognised if its text contained "dps". The spec's item `{summaryId, accountNo, Target, Amount}` has no such field, so almost no real DPS would ever appear. | A probe of the old parser with `accountNo: "TS-0042"` returned no DPS line. | New `DpsHolding.fromRaw`: JSON, case-insensitive keys, lenient numbers. It reads `accountNo` and `Amount` (shown as Balance), and an item is skipped when a value mentions FDR. The form now has one line per DPS instead of the first only. |
| `SyncDao` stored each `termSavings` item with `Map.toString()`, which is not JSON. | `sync_dao.dart` | It now stores `jsonEncode(item)`. No migration is needed: the rows are rewritten on every sync, and the live export has always sent `termSavings: []`. |

This corrects task §9 "Savings balance shown / Savings collection seed": v1.0 kept the existing seed-from-balance behaviour, which was wrong.

**Tests:** `flutter test` gives **298 passed** (was 293). `flutter analyze` is clean. New and changed tests:
- savings start blank
- multiple DPS
- lenient DPS numbers
- FDR and unreadable items skipped
- DPS with no target
- `SyncDao` round-trips a spec-shaped `termSavings` item as JSON that the parser reads

T01, T09, T12 and T15 have updated expectations, because savings no longer pre-fill.

**Questions for the vendor** (not fixable client-side):
1. **Amount types.** `collection.md` types every amount as `int`, but loan dues carry paisa (296 of 360 in register 1, e.g. `6694.87`) and the app sends decimals (`217.0`). Are the collection amounts `decimal`? If they really are `int`, how should a due with paisa be paid?
2. **`transactionDate` format** for `collection/bulk` and `collection/single`. The spec says only `date`; the app sends `MM/dd/yyyy`.
3. **DPS vs FDR.** How does a `termSavings[]` item say whether it is a DPS or an FDR? The spec's item has no type field.
4. **Permissions.** `login.md` promises `Menu[]` with `Add`/`Edit`/`View`/`approved`. The live login for 4899, 4202, 7700 and 6613 returns no `Menu`.
5. **Port 802 is down.** Every request gets IIS *500.30 — app failed to start*, including with no token. Login on port 800 works.

---

## 1. Summary

- The group's member list is read-only. Each row shows name, code, and the due amount, or ✓ with the collected amount. Tapping a row opens the member's form.
- The form is still a bottom sheet. It has one line per section:
  - **Compulsory and Voluntary:** balance, Coll., Refund.
  - **Each loan:** Due, Target (— when null), Coll., and a Rebate checkbox. Ticking Rebate replaces Coll. with Rebate amt.
  - **DPS:** Target and Coll.
- Cash In and Cash Out update live in the header.
- Refunds are limited to 1,000 combined and to each saving's own balance. A refund over a limit blocks Save and the reason is shown. Amounts are never silently clamped.
- The DPS minimum is gone.
- A rebate travels to the outbox as `loanRebateAmount` and counts in Cash In and in the stored totals.

## 2. Files changed

| Action | Path | Note |
|---|---|---|
| created | `lib/features/collection/domain/entities/member_collection_form.dart` | `MemberCollectionForm`, `CollectionRule`, `kMaxCombinedRefund`, and `RowEntry`/`DpsEntry` (moved from the cubit). The `DpsHolding` parser moved here from the widget. |
| modified | `lib/features/collection/presentation/widgets/member_collection_detail_sheet.dart` | Rewritten. Renders the form and forwards edits to it. |
| modified | `lib/features/collection/presentation/widgets/member_collection_row.dart` | Rewritten as a `StatelessWidget` with no input; tapping opens the sheet. |
| modified | `lib/features/collection/presentation/cubit/collection_sheet_cubit.dart` | Re-exports `RowEntry`/`DpsEntry`. `saveEntry` builds loan lines from both collections and rebates. |
| modified | `lib/features/collection/domain/entities/collection_payload.dart` | Adds `rebateTotal`; `total` includes it. Keys are unchanged. |
| modified | `lib/core/database/daos/collection_dao.dart` | `loanAmount` = `loanTotal + rebateTotal` |
| modified | `lib/features/collection/presentation/screens/collection_sheet_screen.dart` | Comments only (no longer "inline"). |
| modified | `lib/config/l10n/app_en.arb`, `app_bn.arb` and generated `app_localizations*.dart` | 4 keys added, 2 removed, 1 reworded |
| created | `test/features/collection/member_collection_form_test.dart` | T01–T09, plus 7 more |
| created | `test/features/collection/collection_rebate_save_test.dart` | T10, T11 |
| created | `test/features/collection/member_collection_detail_sheet_test.dart` | T12, T13, T14 (at 1.0, 1.3 and 2.0×) |
| modified | `test/features/collection/member_collection_row_test.dart` | Rewritten; T15 |
| modified | `docs/feature/collection_sheet.md`, `docs/feature/README.md`, `CLAUDE.md`, `AGENTS.md`, `README.md` | Rules and counts |

## 3. Database

- Migration: None. `schemaVersion` stays at 2.
- Upgrade on fresh DB: not applicable · Downgrade: not applicable.
- Config keys seeded: none.

## 4. API changes

| Method & path | Change | docs/api file updated |
|---|---|---|
| `POST collection/bulk`, `collection/single` | Payload content only. A rebated loan is sent as `{loanSummaryId, loanCollectionAmount: 0, loanRebateAmount: X}`. A line is dropped only when both amounts are 0. | no — this is unverified (Blocker 7), so it is deliberately not added to the API Reference |

New error codes: none.

## 5. Tests

| Run | Command | Result |
|---|---|---|
| This task | `flutter test --plain-name "[TASK-001]"` | 20 passed, 0 failed |
| Regression | `offline_loop_test.dart`, `submissions_test.dart`, `collection_migration_test.dart` (inside the full suite) | pass |
| Lint/type | `flutter analyze` | No issues found (`ruff`/`mypy` do not apply) |
| Brand check | no script in this repo; `branding_test.dart` passes in the full suite | pass |
| Full suite | `flutter test` | **293 passed**, 0 failed (was 277) |

Test ids implemented vs task §12:

| Test id | Status | Note |
|---|---|---|
| TASK-001-T01 | pass | |
| TASK-001-T02 | pass | Also checks that unticking restores the collection |
| TASK-001-T03 | pass | |
| TASK-001-T04 | pass | Asserts Cash Out stays 1,100 (not clamped) |
| TASK-001-T05 | pass | |
| TASK-001-T06 | pass | |
| TASK-001-T07 | pass | |
| TASK-001-T08 | pass | |
| TASK-001-T09 | pass | |
| TASK-001-T10 | pass | Through the real cubit and an in-memory Drift DB |
| TASK-001-T11 | pass | Also asserts the stored parts sum to `totalAmount` |
| TASK-001-T12 | pass | |
| TASK-001-T13 | pass | Also checks that 400 + 600 re-enables Save |
| TASK-001-T14 | pass | Run at 1.0, 1.3 and 2.0×, 320 px, real insets, before and after ticking Rebate |
| TASK-001-T15 | pass | Four cases: no input, tap opens, save commits, dismiss commits nothing |

Extra tests added beyond the task, and why:
- A voluntary refund with a null balance is rejected, because a missing balance must not mean unlimited.
- An overpaid loan becomes a credit, not a line.
- DPS seeds from its target.
- An already-collected member re-seeds from what was saved.
- `nothingToSave`.
- 400 + 600 is allowed.
- Every loan in `test/fixtures/export_register_1.json` seeds `target ?? due` and `realizableAmount ?? 0`, so the real 95% and 82% null rates are covered by captured data.
- The row keeps its layout tests at three font scales.

## 6. Manual checks

None were run in this session; all of M01–M05 are pending.

| ID | Done by | Result / steps for Riadul |
|---|---|---|
| TASK-001-M01 | Riadul (pending) | Open Collection → register → group. The rows have no input box. Tap a member and the form sheet opens. |
| TASK-001-M02 | Riadul (pending) | Enter Refund 500 (compulsory) and 600 (voluntary). Save is greyed out and "Total refund cannot exceed 1,000.00." is shown. Change compulsory to 400 and Save enables. |
| TASK-001-M03 | Riadul (pending) | Tick Rebate on a loan. Coll. becomes Rebate amt, pre-filled where the loan has a realizable amount, and Cash In changes. |
| TASK-001-M04 | Riadul (pending) | Switch to BN at Android font size 200% and open a member with loans. Lines stack, nothing overflows, and figures are in Latin digits. |
| TASK-001-M05 | Riadul (pending) | Turn on airplane mode, save a member with a rebate, then open Sync. The entry is queued and the row shows ✓ with the amount. Debug builds use the mock upload adapter. |

## 7. Deviations from the task

- **The form file is in `domain/entities/`, as §6 says, and it also holds `RowEntry` and `DpsEntry`.** The domain cannot import the presentation cubit, so the two classes moved there. The cubit re-exports them, so the screen and the row did not need new imports.
- **An overpaid-loan credit card now appears after the loan lines,** not in its original position among them. The form keeps lines and credits as separate lists.
- **A zero seed shows as an empty box, not `0.00`.** This applies to every input: a blank rebate when `realizableAmount` is null, a refund with nothing in it, and so on.
- **Re-opening a collected member seeds DPS from the saved `termSavingAmount` when it is above 0.** §9 did not say how DPS should re-seed.

## 8. Spec problems found

### SP-1: The DPS lines in a queued payload are lost before upload (an existing bug, not introduced here)
- **Where:**
  - `lib/features/collection/domain/usecases/push_outbox_usecase.dart` → `_decode`
  - `HttpUploadPort` re-serialises the decoded payload.
- **Problem:** `_decode` rebuilds `CollectionPayload` from the stored JSON but never reads `dps` (or `fdr`). The upload therefore sends `dps: []` even when the officer collected DPS. Loan rebate *is* decoded, so this task's change survives upload. This is masked today because `termSavings` is always empty on the server.
- **Options:**
  - A) Decode `dps` and `fdr` in `_decode`.
  - B) Upload the stored `payloadJson` verbatim instead of decoding and re-encoding it.
- **Recommendation:** B. The outbox comment already says the body is "built at save time", and B is exactly that.
- **Affects:** a follow-up task. No SRS change needed.

### SP-2: Is a rebate cash?
- **Where:** task §9 (Cash In).
- **Problem:** The brief counts the rebate in Cash In. A rebate is usually a waiver on early settlement, not cash handed over.
- **Options:**
  - A) Keep it in Cash In.
  - B) Show it but exclude it from Cash In and from `totalAmount`.
- **Recommendation:** Confirm with COAST. The change is two lines: `MemberCollectionForm.cashIn` and `CollectionPayload.total`.
- **Affects:** Blocker 7 (ask alongside the payload questions).

## 9. Dependencies added

None.

## 10. Strings needing BN review

| Key | English | Bangla (draft) |
|---|---|---|
| `collectionRefundTooLarge` | Total refund cannot exceed {cap}. | মোট ফেরত {cap} এর বেশি হতে পারবে না। |
| `collectionRefundOverBalance` | Refund cannot exceed the balance. | ফেরত জমার চেয়ে বেশি হতে পারবে না। |
| `collectionRebateAmount` | Rebate amt | রেয়াতের পরিমাণ |
| `collectionTapToCollect` | Tap to collect | আদায় করতে চাপুন |
| `collectionCollect` | Coll. | আদায় |

`collectionTapToCollect` uses চাপুন, to match the existing `rowTapToEdit`, rather than the draft's ট্যাপ করুন. The reworded refund message no longer hard-codes Bangla digits (`১,০০০`); the cap is passed in Latin digits.

## 11. Follow-ups / tech debt

- SP-1: upload the stored payload verbatim, so DPS (and FDR) are not lost.
- `SheetMember.totalDue`, the list's "Due" figure, still uses `due`, while the form seeds loans from `target ?? due`. The two differ only for the ~5% of loans that have a target.
- `HttpUploadPort` still treats success as all-or-nothing; the per-item response handling is unchanged (out of scope).

## 12. Docs updated

- [x] `docs/feature/collection_sheet.md` and the count in `docs/feature/README.md` (this repo has no `docs/api/` or `docs/architecture/`)
- [ ] `docs/PROGRESS.md` / `docs/HANDOVER.md` — not present in this repo
- [x] `CLAUDE.md` test and key counts (30 files / 293 tests / 274 keys); `AGENTS.md` and `README.md` counts

## 13. Suggested next step

Run M01–M05 on a device, then review and merge the draft PR. Riadul to decide SP-2 (is a rebate cash?) with COAST. SP-1 is a small, self-contained next task.
