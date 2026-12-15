# TASK-001-collection-entry-redesign

| Item | Detail |
|---|---|
| Version | 1.0 |
| Date | 05 Oct 2026 |
| Slice | M2 — Collection (F-04, [docs/feature/collection_sheet.md](../feature/collection_sheet.md)) |
| Depends on (must be merged) | None |
| Blocked by | None for the client build. How the server treats a rebate is unverified (API Blockers 7 and 8). |
| Full suite | Recommended: yes — the outbox payload and the `CollectionDao` stored totals change. Approved: no |
| Merge into develop | after Riadul review — this changes payment logic (cash in, cash out, refunds) |

---

## 1. Goal

The group screen becomes a read-only member list. Tapping a member opens their collection form as a bottom sheet. The form has one horizontal row per section: Compulsory, Voluntary, each Loan, and DPS. Cash In and Cash Out update live at the top of the form.

Two rules change. Loan rebate becomes collectable. Refunds follow one combined rule: **compulsory refund + voluntary refund ≤ 1,000**.

## 2. Context — read before starting

- `CLAUDE.md` → *Invariants*, and *The API will surprise you* → the write-side table.
- [docs/feature/collection_sheet.md](../feature/collection_sheet.md) — the current rules for this feature.
- [docs/in/collection_design.pdf](collection_design.pdf) — the original layout. **This task overrides parts of it:**
  - rule 3 — the refund cap is now combined, see §9
  - rule 7 — rebate is now enabled
  - rule 8 — DPS may be collected below its target
  - the checkboxes on the savings, loan due/target and DPS lines are removed
- [docs/out/COAST_MFI_API_Reference.md](../out/COAST_MFI_API_Reference.md):
  - the collection payload section
  - the observations table: `target` is null for 95% of loans, `realizableAmount` is null for 82%, and `termSavings[]` is empty for every member
- [docs/out/COAST_MFI_API_Blockers.md](../out/COAST_MFI_API_Blockers.md) → Blockers 7 and 8.
- `test/features/collection/offline_loop_test.dart` — the whole offline → queue → sync path.
- Pattern to follow for domain rules: `lib/features/member_entry/domain/entities/member_validation.dart` and `member_form.dart`.

## 3. Requirements covered

| ID | Requirement (short) | Covered fully / partly |
|---|---|---|
| COL-01 | The member list under a group is read-only. Each row shows name, code, and the due amount (or the collected amount). | fully |
| COL-02 | Tapping a member opens their basic information and the collection inputs. | fully |
| COL-03 | Compulsory row, on one line: balance, Collection input (any amount ≥ 0), Refund input. | fully |
| COL-04 | Voluntary row, on one line: the same as COL-03. | fully |
| COL-05 | Compulsory refund + voluntary refund must not exceed 1,000. | fully |
| COL-06 | Loan row, on one line: Due and Target are shown. The Collection input is pre-filled from target and editable. A Rebate checkbox swaps Collection for a Rebate input, pre-filled from `realizableAmount` and editable. | fully |
| COL-07 | DPS row, on one line: Target is shown. The Collection input is pre-filled from target and accepts any amount. | partly — the server has never sent DPS data, so it is only reachable through the existing parser |
| COL-08 | Cash In = Compulsory + Voluntary + each loan's (Collection or Rebate) + DPS. Cash Out = Compulsory refund + Voluntary refund. | fully |

## 4. In scope

- A pure domain form model, `MemberCollectionForm`, with no Flutter imports. It owns:
  - the seeds
  - Cash In and Cash Out
  - the refund rules
  - the rebate toggle per loan
  - `toRowEntry()`

  Move the `DpsHolding` / `_firstDps` parser into it as well; today it lives in the widget file.
- A rewrite of the detail-sheet layout to the horizontal rows in §10. All the sheet's logic is read from the form model.
- A rewrite of `MemberCollectionRow` as a read-only row that opens the sheet when tapped.
- Carry rebate through the whole save path: `RowEntry` → `CollectionPayload.loans[].rebateAmount` → outbox JSON → `collection_records` totals.
- EN and BN strings for everything new.

## 5. Out of scope (do not build)

- Renaming payload keys, or changing the `transactionDate` format.
- Any change to the network or upload code, including reading `HttpUploadPort`'s per-item response.
- Parsing the real DPS / FDR shape. Keep the existing heuristic; only move it.
- FDR collection.
- The registers and groups screens.
- The group summary bar at the bottom of the sheet screen. Its only change is that rebate now counts in `collectedAmount`, which happens through `totalAmount`.

## 6. Files

| Action | Path | Purpose |
|---|---|---|
| create | `lib/features/collection/domain/entities/member_collection_form.dart` | Seeds, Cash In/Out, refund rules, rebate toggle, `toRowEntry()`, and the moved `DpsHolding` parser. No Flutter imports. |
| modify | `lib/features/collection/presentation/widgets/member_collection_detail_sheet.dart` | Horizontal rows, the rebate swap, Cash In/Out in the header, and the rule message in the footer. Remove the savings, due, target and DPS checkboxes and `_EntryLineDisabled`. |
| modify | `lib/features/collection/presentation/widgets/member_collection_row.dart` | Read-only row: name, code, and either Due + total or ✓ + collected amount. Tapping it opens the sheet and commits the `RowEntry` the sheet returns. Remove `InlineAmountField`, `_rowFocus`, `_onFocusChange`, `_commitDirect` and the per-row controllers. |
| modify | `lib/features/collection/presentation/cubit/collection_sheet_cubit.dart` | Add `RowEntry.rebates` (`Map<int, double>`, keyed by `loanSummaryId`) and include it in `total`. `saveEntry` builds `LoanCollection(collectionAmount, rebateAmount)` and drops a line only when both are 0. |
| modify | `lib/features/collection/domain/entities/collection_payload.dart` | Add a `rebateTotal` getter, and include rebate in `total`. The `toJson()` keys stay unchanged. |
| modify | `lib/core/database/daos/collection_dao.dart` | Store `loanAmount` as `loanTotal + rebateTotal`, so the stored parts still add up to `totalAmount`. |
| modify | `lib/config/l10n/app_en.arb`, `lib/config/l10n/app_bn.arb` | The new and reworded keys in §10. Delete `collectionDpsBelowTarget` and `collectionRefundCap` once they are unused. |
| create | `test/features/collection/member_collection_form_test.dart` | Rule tests T01–T09 |
| create | `test/features/collection/member_collection_detail_sheet_test.dart` | Widget tests T12–T14 |
| modify | `test/features/collection/member_collection_row_test.dart` | Rewrite for tap-to-open (T15). The fast-path tests are deleted. |
| modify | `test/features/collection/offline_loop_test.dart` | Add T10 and T11 (the rebate payload and stored totals), or put them in a new file next to it. |
| modify | `docs/feature/collection_sheet.md`, `CLAUDE.md`, `AGENTS.md`, `README.md` | The new rules, and the test count |

Stop and ask if the real file list is much larger than this.

## 7. Data model and migration

None. `schemaVersion` stays at 2.

- Rebate is folded into `collection_records.loan_amount`, and therefore into `total_amount`.
- A separate rebate column would add nothing. The record already cannot recover a per-loan split, and the outbox `payloadJson` keeps the exact per-loan rebate.
- Migration name: none.
- Seeded config keys: none.

## 8. API changes

No new calls and no new routes. **What the payload carries changes:**

| Method & path | Role | Request | Response | Errors |
|---|---|---|---|---|
| `POST collection/bulk`, `collection/single` (unchanged, still behind the mock in debug) | officer | A rebated loan line is sent as `{loanSummaryId, loanCollectionAmount: 0, loanRebateAmount: X}`. A collected line is sent as `{…, loanCollectionAmount: X, loanRebateAmount: 0}`. A line where both are 0 is omitted. | unchanged | unchanged |

This is unverified against the server (Blocker 7). Record it in the task report, and do not add it to the API Reference as a verified fact.

## 9. Business rules and config

| Rule | Value / source | Config key |
|---|---|---|
| Savings balance shown | `member.compulsoryAmount` / `member.voluntaryAmount`. This is the current treatment; the export sends only one figure per saving. | — |
| Savings collection seed | The same figure, editable to any amount ≥ 0. A collected member re-seeds from the saved `CollectionRow`. | — |
| Refund — per saving | Each refund ≤ that saving's balance | — |
| Refund — combined | compulsory refund + voluntary refund ≤ **1,000**. For example, 500 + 500 is accepted; 500 + 600 = 1,100 is rejected; 400 + 600 is accepted. | `kMaxCombinedRefund` (const in the form model) |
| Refund over a limit | Save is **blocked** and the footer shows the reason. Never clamp the amount silently — the current `_cashOut` clamps, and that must be removed. | — |
| Loan collection seed | `target ?? due`, only for loans with `due > 0`. A loan with a negative due keeps the existing credit card and has no inputs. | — |
| Loan target shown | `target` if present, otherwise `—` | — |
| Rebate checked | The Collection input for that loan is hidden. The Rebate input is shown, seeded from `realizableAmount`, or blank when that is null. The loan then counts its rebate, not its collection. | — |
| Rebate unchecked again | The Collection input comes back with the value it had. The rebate is not sent. | — |
| DPS collection seed | DPS target, editable to any amount ≥ 0. The *not below target* rule is removed. | — |
| Cash In | compulsory + voluntary + Σ per loan (rebate if checked, otherwise collection) + DPS | — |
| Cash Out | compulsory refund + voluntary refund | — |
| Nothing to save | If Cash In and Cash Out are both 0, Save is disabled. A visit where no money changed hands is not recorded. | — |
| Re-opening a collected member | Savings and refunds re-seed from the saved `CollectionRow`, as today. Loans re-seed from `target ?? due`, because the per-loan split is not stored. | — |

**Rebate counts as Cash In because the brief says so.** If COAST later confirms that a rebate is a waiver rather than cash handed over, Cash In changes in one place: the form model.

## 10. UI and copy

Reuse the existing keys: `collectionCashIn`, `collectionCashOut`, `collectionBalance`, `collectionDue`, `collectionLoan`, `collectionLoanTarget`, `collectionRebate`, `collectionRefund`, `collectionDps`, `collectionDpsTarget`, `collectionCompulsorySaving`, `collectionVoluntarySaving`, `collectionMemberStateQueued`, `actionSave`.

| Key | English | বাংলা |
|---|---|---|
| `collectionCollect` (new) | Coll. | আদায় |
| `collectionRebateAmount` (new) | Rebate amt | রেয়াতের পরিমাণ [BN-REVIEW] |
| `collectionRefundTooLarge` (reword) | Total refund cannot exceed {cap}. | মোট ফেরত {cap} এর বেশি হতে পারবে না। [BN-REVIEW] |
| `collectionRefundOverBalance` (new) | Refund cannot exceed the balance. | ফেরত জমার চেয়ে বেশি হতে পারবে না। [BN-REVIEW] |
| `collectionTapToCollect` (new) | Tap to collect | আদায় করতে ট্যাপ করুন [BN-REVIEW] |

`{cap}` is passed in already formatted through `MoneyText.format`, so it stays in Latin digits. The current BN string hard-codes `১,০০০`, which breaks the Latin-digits invariant; the reword fixes that.

Screens and states:

- **Member list row**
  - Shows name and code.
  - Not yet collected: *Due* + total due.
  - Collected: ✓ + collected amount, with the existing success tint.
  - The whole row is the tap target; the chevron is only a visual cue.
  - The row contains no text field.
- **Sheet header:** name and code, then the Cash In and Cash Out boxes, which update as the officer types.
- **Compulsory / Voluntary row:** `[Compulsory / bal: N]  [Coll ▢]  [Refund ▢]`
- **Loan row:**
  - The line reads `[Loan · component / Due N · Target N|—]  [Coll ▢]  [☐ Rebate]`.
  - When Rebate is checked, `[Rebate amt ▢]` takes the place of `[Coll ▢]` on the same line.
- **Loan with negative due:** the existing credit card, unchanged.
- **DPS row:** `[DPS / Target N]  [Coll ▢]`. It is shown only when the member has a DPS.
- **Narrow or large text:** below 340 px width, or at a text scale above 1.3, the label block stacks above the inputs. This is the same breakpoint `MemberCollectionRow` uses today.
- **Footer:**
  - When a rule fails, the first failing rule is shown in `AppColors.danger`.
  - Save is disabled while any rule fails or while nothing is entered.
- **Loading / empty states:** unchanged — they live in `CollectionSheetScreen`.

## 11. Implementation notes and constraints

- **Saving never touches the network.** The sheet pops a `RowEntry`, the row calls `onCommit`, and the cubit calls `CollectionDao.saveCollection`. That path stays exactly as it is.
- All the logic goes in `MemberCollectionForm` and is unit-tested without pumping a widget. The sheet only renders the form and forwards edits to it — the same split as member entry.
- Every amount goes through `MoneyInput.parse` / `MoneyInput.format`, and every displayed figure through `MoneyText`. Amounts stay in Latin digits in BN. Do not construct a `DateFormat`.
- Create controllers in `initState` and dispose of them. Keep the sheet's `viewInsets.bottom` padding so the keyboard does not cover the footer.
- `CollectionPayload` key names stay exactly as they are; the unverified contract lives in that one file.
- `target` and `realizableAmount` are mostly null in the live data, so both seeds must fall back cleanly. Use real loans from `test/fixtures/export_register_1.json` where a test needs them.
- `outbox_entries` is shared with member entry and loan proposal. Nothing here should change ordering, retry, or pending counts.
- No hard-coded colours; use `AppColors`. Red means a rule violation only.
- A re-sync must not disturb a saved collection. This is unaffected, but keep `offline_loop_test.dart` green.

## 12. Tests

Prefix every test description with `[TASK-001]`.

| ID | Type | Setup / input | Expected result |
|---|---|---|---|
| TASK-001-T01 | unit | compulsory 200, voluntary 50, loan 500, DPS 100 | Cash In = 850 |
| TASK-001-T02 | unit | loan with collection 500, rebate checked, rebate 300 | that loan adds 300 to Cash In, not 500 |
| TASK-001-T03 | unit | refunds 500 + 500, both balances ≥ 500 | valid; Cash Out = 1,000 |
| TASK-001-T04 | unit | refunds 500 + 600, both balances ≥ 600 | invalid, combined-refund error |
| TASK-001-T05 | unit | compulsory balance 300, compulsory refund 400 | invalid, over-balance error |
| TASK-001-T06 | unit | loan with `target` null / `target` 400 (due 500) | collection seed = 500 / 400 |
| TASK-001-T07 | unit | `realizableAmount` null / 7688.92 | rebate seed blank / 7688.92 |
| TASK-001-T08 | unit | DPS target 500, collection 200 | valid — no below-target rule |
| TASK-001-T09 | unit | `toRowEntry()` with one loan rebated | `rebates[id]` = X, and `loans` has no entry for that id |
| TASK-001-T10 | unit | cubit `saveEntry` with one rebated loan, one collected loan, and one loan at 0 | payload `loan[]` has two lines: `{loanCollectionAmount: 0, loanRebateAmount: X}` and `{loanCollectionAmount: Y, loanRebateAmount: 0}`; the zero line is dropped |
| TASK-001-T11 | integration (in-memory Drift) | save a collection with a rebate, then save it again | `loanAmount` and `totalAmount` include the rebate; the second save replaces the record and its pending outbox row |
| TASK-001-T12 | widget | tap the Rebate checkbox on a loan | that loan's Coll field disappears, Rebate amt appears, and Cash In updates |
| TASK-001-T13 | widget | enter refunds 500 + 600 | Save is disabled and the combined-refund message is shown |
| TASK-001-T14 | widget | 320 px wide, text scale 2.0, `tester.view.padding` set to real insets, a member with 2 loans and a DPS | no overflow |
| TASK-001-T15 | widget | `MemberCollectionRow` | contains no `TextField`; tapping opens the sheet; Save calls `onCommit` with the entered `RowEntry` |

Run:
```bash
flutter test --plain-name "[TASK-001]"
```

## 13. Manual checks (for Riadul)

| ID | Steps | Expected |
|---|---|---|
| TASK-001-M01 | Open Collection → register → group. | Read-only rows (name, code, due). Tapping a member opens the sheet. |
| TASK-001-M02 | Enter compulsory refund 500 and voluntary refund 600. | Save is disabled with the combined-refund message. Change them to 400 + 600 and Save is enabled. |
| TASK-001-M03 | On a loan, tick Rebate. | Coll is replaced by Rebate amt (pre-filled where the loan has a realizable amount). Cash In changes to match. |
| TASK-001-M04 | Switch to BN at Android font scale 200%, then open a member with loans. | Rows stack and nothing overflows. Amounts are in Latin digits. |
| TASK-001-M05 | Turn on airplane mode, save a member with a rebate, then open the Sync tab. | The entry is queued, the row shows ✓ and the amount, and the queued payload carries `loanRebateAmount`. |

## 14. Regression scope

- Earlier tasks whose files this task touches: none (this is the first TASK). Existing tests on the same files:
  - `test/features/collection/offline_loop_test.dart`
  - `test/features/collection/member_collection_row_test.dart` (rewritten)
  - `test/features/submissions_test.dart`
  - `test/core/database/collection_migration_test.dart`
- Full suite recommended: **yes** — the outbox payload and `CollectionDao` totals change.

## 15. Definition of done

- [ ] All tests in §12 pass, and the regression tests in §14 pass.
- [ ] `flutter analyze` is clean. (`ruff` and `mypy` do not apply — there is no backend in this repo.)
- [ ] There is no brand-vocabulary check in this repo. Instead, there are no hard-coded colours, and blue/red stay apart (`branding_test.dart` passes).
- [ ] There are no hard-coded user-facing strings. EN and BN are added, `flutter gen-l10n` has been run, and `untranslated_bn.txt` is `{}`.
- [ ] `dart run build_runner build` has been run if any annotated class changed.
- [ ] The test count is updated in `CLAUDE.md`, `AGENTS.md` and `README.md` to match `flutter test`.
- [ ] The report is written to `docs/out/TASK-001-collection-entry-redesign.md` from `docs/template/TASK_OUT.md`.
- [ ] Committed on `task/TASK-001-collection-entry-redesign` with `TASK-001:` messages, and pushed.
- [ ] A **draft** PR is opened against `develop` for Riadul's review. Do not auto-merge.

## 16. Docs to update

- [ ] `docs/feature/collection_sheet.md`:
  - the read-only list
  - the horizontal sheet
  - the rebate
  - the combined refund rule
  - DPS with no minimum
  - a note that design PDF rules 3, 7 and 8 are superseded by this task
- [ ] `CLAUDE.md`, `AGENTS.md`, `README.md` — the test count.
- [ ] `docs/out/COAST_MFI_API_Reference.md` — no change. The rebate payload stays unverified until a real POST succeeds.
- [ ] `docs/PROGRESS.md` / `docs/HANDOVER.md` — not present in this repo; nothing to update.

## 17. Change log

| Version | Date | Change |
|---|---|---|
| 1.0 | 05 Oct 2026 | Initial, written from the collection redesign brief. Clarified with the user: the combined refund is ≤ 1,000, the member list is read-only with tap-to-open, and the form stays a bottom sheet. |
