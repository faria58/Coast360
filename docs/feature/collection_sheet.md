# Collection (daily sheet) · #F-04

**Status: Live (client-side).** The officer's loop — recording cash physically taken.

## Purpose

An officer stands in front of a group and works down the member list in register order. The list is read-only; tapping a member opens their collection form (a bottom sheet), and saving it writes that member to the device immediately, offline. Redesigned in TASK-001 ([docs/in/TASK-001-collection-entry-redesign.md](../in/TASK-001-collection-entry-redesign.md)).

## Screens & routes

- `/collection` → `groups/:registerId` → `sheet/:groupId` — a nested stack inside the Collection bottom-nav branch, so the sheet keeps its scroll position while the officer checks Sync.
- `CollectionRegistersScreen` — auto-skips when only one register exists (extra tap = friction).
- `CollectionGroupsScreen` — shows per-group completion progress: "which group next?" at a glance.

## Key files

- `features/collection/presentation/screens/collection_sheet_screen.dart`, `.../widgets/member_collection_row.dart` (read-only, tap to open), `.../widgets/member_collection_detail_sheet.dart` (the form).
- `features/collection/domain/entities/member_collection_form.dart` — **every form rule**: seeds, Cash In/Out, refund limits, rebate toggle, `RowEntry`. Pure Dart, unit-tested without a widget.
- `features/collection/presentation/cubit/collection_sheet_cubit.dart` — `SheetMember`, `totalDue`, `saveEntry`.
- `core/database/daos/collection_dao.dart` — `saveCollection`, `watchGroupCollections`, `collectionFor`.
- `features/collection/domain/entities/collection_payload.dart` — the unverified payload contract (see below).
- `core/services/working_date_service.dart` — the working date the sheet stamps against.

## API interactions

**None on save.** `saveCollection` writes the outbox row + daily-sheet record in one Drift transaction and returns — that's cash in the officer's hand, and the save must not fail for connectivity. Upload happens later on the Sync tab (F-05). The only network that sits behind this feature is `BulkProcess/Export` (F-03) which populated the sheet's data.

## Business rules & invariants

- **Saving a collection never touches the network.** One Drift transaction, two tables, done.
- **The form, one line per section:** Compulsory and Voluntary show balance, Coll. and Refund; each loan shows Due and Target (— when null), Coll. and a Rebate checkbox; DPS shows Target and Coll.
- **Seeds:** savings start **blank** — `compulsoryAmount` / `voluntaryAmount` are the member's *balances* (median 7,300 in the live export; the vendor spec annotates them `//10000`), used only to cap refunds; loan collection from `target` only — **blank when there is no target** (null for 95% of live loans), never the due, which is the whole outstanding balance and stays shown beside the box; rebate from `realizableAmount`, blank when null (82%); each DPS from its target. Any amount ≥ 0 may be entered. A collected member re-seeds savings and refunds from the saved record.
- **Field spellings:** the live server sends `target` / `realizableAmount` / `generalSaving`; the vendor spec writes `Target` / `RealizableAmount` / `generalSavings`. `ExportLoanModel` and `ExportMemberModel` read either (`readEitherCase`, `readGeneralSaving`), the live spelling winning.
- **The list's Due is loans only** (`SheetMember.totalDue`) — never the savings balances.
- **DPS:** one line per `termSavings[]` item, read by `DpsHolding.fromRaw` from the vendor spec's `{summaryId, accountNo, Target, Amount}` (case-insensitive, lenient numbers). There is no DPS/FDR discriminator, so an item is a DPS unless a value mentions FDR — open with the vendor. `SyncDao` stores each item as real JSON.
- **Rebate replaces collection** for that loan: ticked, the Coll. box becomes Rebate amt and the loan counts its rebate. Sent as `loanCollectionAmount: 0, loanRebateAmount: X` — unverified (Blocker 7).
- **Cash In** = compulsory + voluntary + each loan's collection or rebate + DPS. **Cash Out** = compulsory refund + voluntary refund.
- **Refunds:** compulsory + voluntary ≤ **1,000 combined** (500 + 500 ok, 500 + 600 not), and each ≤ its own balance. Over a limit, Save is blocked with the reason — never silently clamped.
- **No DPS minimum** — collecting below target is allowed.
- Design PDF rules 3, 7 and 8 and its checkboxes are **superseded** by TASK-001.
- On save, zero loan lines are dropped (an untouched component is not a payment of nothing). Rebate folds into `collection_records.loan_amount` so the stored parts still sum to `total_amount`.
- **One collection per member per working date** — `UNIQUE (member_id, working_date)` on `collection_records`. Re-saving edits today's visit; the superseded outbox entry is removed unless already accepted (`saveCollection`). **If that entry is being sent right now, the re-save is refused** (`CollectionBeingSent`) and the officer is told to try again — replacing it would lose track of a request already on the wire.
- **The form can be seeded from a queued payload** (`MemberCollectionForm.seed(queued: …)`) — used by the Sync screen's edit. Every entered figure then comes from the queue; balance, due and target still come from the synced data. `buildCollectionPayload` is the one form→payload mapping, shared by this tab and the Sync edit.
- **`totalDue` = compulsory + voluntary + loans with `due > 0`.** Negative dues are a *credit* (overpaid member) and must not offset another loan's due — a collected act would understate what the officer should take.
- **Fixed-height layouts with text break in the field** (large font scales, wordier Bangla — see Dashboard's `dashboardHeaderHeight`). A fixed-height layout's test must supply real insets via `tester.view.padding`.
- Working date is written from the officer's chosen date (`WorkingDateService`), never the device clock.

## The payload contract is unverified

`CollectionPayload.toJson()` field names and `sourceBy: "M"` are **transcribed from the written spec**. The date is the one part tested: the first real POST (06 Oct 2026) refused the spec's `MM/dd/yyyy` with a 400, so it is now ISO 8601. No upload has yet been accepted (see F-05). Keep the names **in that one file and its adapters**; when the real contract lands, the change is localised, not scattered across screens.

## Tests

- `test/features/collection/offline_loop_test.dart` — the whole offline → queue → sync → confirm path, crash recovery, idempotency. Read first.
- `member_collection_form_test.dart` — every form rule, including real captured loans.
- `member_collection_detail_sheet_test.dart` — rebate swap, blocked Save, layout at 2x on 320px.
- `member_collection_row_test.dart` — read-only row, tap to open, commit on save.
- `collection_rebate_save_test.dart` — rebate through the payload and the stored record.

## Vendor dependencies

- Blocker 7 — dup protection, stale `loanSummaryId` behaviour, `statuscode` meaning.
- Blocker 8 — test host, since only live production exists. A POST writes real records; `transactionDate` format still unconfirmed.