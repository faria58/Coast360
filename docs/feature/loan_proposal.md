# Loan proposal · #F-07

**Status: Form live, queued only.** The proposal can be drafted and stored offline; there is **no submission endpoint** — held in the outbox as this app's own JSON until the vendor supplies a contract.

## Purpose

An officer picks group → member → loan component → loan purpose in a cascade, types a proposed amount inside the component's band, adds employment and guarantors, and stages the proposal. It can be raised in a village with no signal.

## Screens & routes

- `/loan-proposal` — drawer destination → `LoanProposalScreen`, driven by `LoanProposalCubit`.

## Key files

- `features/loan_proposal/presentation/screens/loan_proposal_screen.dart`, `presentation/cubit/loan_proposal_cubit.dart`.
- `core/database/tables/outbox_tables.dart` (`OutboxType.loanProposal`), `core/database/daos/submission_dao.dart` (`enqueue`), `core/database/daos/sync_dao.dart`, `core/services/working_date_service.dart`.

## How it works

Everything the form needs comes from **the local database** (`loan_proposal_cubit.dart:90` — comments say it: an officer raises a proposal with no signal): `allComponents`, `allPurposes`, `allGroups`, then `membersInGroup(group.id)` and `loansFor(member.id)` on selection.

- Cascade state: group → members; member → their existing loans; component exposes the **amount band**.
- **Amount band is read from the selected component, never hardcoded** — the live data has 22 components with genuinely different limits (the first runs 30,000–99,000), and the web screen shows the band as the officer types.
- `totalSavings` = compulsory + voluntary savings, shown as context; `canSubmit` requires member + component + purpose.

## Submission contract is deliberately this app's names, not the server's

`submit()` queues a payload via `SubmissionsDao.enqueue` with keys `group/member/memberCode/component/purpose/proposedAmount/employment/guarantors/notes` (`loan_proposal_cubit.dart:138`). There is **no endpoint** (Blocker 2), so the stored JSON is the form's own shape — guessing the server's names would give false confidence. When the contract lands, the translation belongs in one adapter next to the enqueue call, mirroring how `CollectionPayload` is isolated (F-04/F-05).

## API interactions

None. No endpoint exists; the proposal never leaves the queue. It is listed in the Sync outbox under "Proposals / stalled", never drained.

## Business rules & invariants

- Queued with **working date from `WorkingDateService`**, never the device clock.
- Guarantors/employment captured as structured lists for the eventual contract, not flattened strings.
- Sequence of selects enforced; you cannot propose without a member, component and purpose.

## Editing a queued proposal (TASK-004)

From the Sync screen's detail sheet, **Edit** pushes `/loan-proposal?outboxId=<id>`; `LoanProposalScreen(outboxId:)` opens in edit mode.

- **`LoanProposalPayload`** (`domain/entities/`) is now the single definition of the queued shape — the same nine keys, in the same order, the cubit wrote before. Proposals already queued on officers' phones decode unchanged (round-trip tested against that exact map).
- `LoanProposalCubit.loadQueued` re-selects group, member, component and purpose **by id from local data**; one a re-sync removed is left empty and listed (`ProposalItem`), and the officer must choose it again. Amount, employment counts and notes are pre-filled.
- Saving replaces the entry **in place** (`SubmissionDao.replaceQueuedPayload`): same row, place in the queue and working date. Refused if the entry is no longer waiting or failed.
- There is still no endpoint, so an edited proposal stays queued.

## Tests

- `features/loan_proposal/loan_proposal_cubit_test.dart` (cascade, band, submit queues `OutboxType.loanProposal`).

## Vendor dependencies

- Blocker 2 — **no proposal endpoint at all**; this feature is structurally complete but queued-only by necessity.