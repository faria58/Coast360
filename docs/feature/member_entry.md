# Member entry · #F-06

**Status: Live & integrated** (routes deployed; the last confirmed gap — six absent present-address location ids — is closed via the dropdown cascade).

## Purpose

Lets an officer register a new member from the field, duplicate-checked against the server, with the full branch's lookup lists available offline-fallback (empty = skip, never a hard error).

## Screens & routes

- `/member-entry` — drawer destination → `MemberEntryScreen`. Multi-section form (personal, guardian, ID, address, socio-economic) with a location cascade and the four image uploads (member photo, signature, NID front/back).

## Key files

- `features/member_entry/presentation/screens/member_entry_screen.dart`.
- `features/member_entry/data/member_remote_data_source.dart` — `checkDuplicate`, `createMember`, `fetchAllDropdownData`, `fetchGeoChildren`, plus the `_camelToPascal` map, `_fileFields`, `MemberDropdownData` / `MemberFormDefaults`.
- `core/database/daos/submission_dao.dart` — `enqueue` for offline paths; `core/database/tables/outbox_tables.dart` (`OutboxType.memberEntry`).

## API interactions

Port **800**, `memberClient` (bearer = module-scoped `token`, the one the member API validates; and its own envelope decode, not `callApi`):

| Call | Purpose |
| --- | --- |
| `GET member/getAllDropDownData` | lookup lists (occupation, qualifications, countries, divisions, …) + form defaults (admissionFee, presentCountryId) |
| `GET mfGlobalDropdown/getGeoLocationByParentId?parentId=` | cascade one level of the location tree |
| `POST member/checker` | duplicate check — a non-success envelope *is* the "already exists (or not found)" answer, message surfaced to the officer |
| `POST member/Create` | create — call only after the checker has cleared |

**Request format (the thing that matters):** writes are `POST` **multipart `FormData`** with **PascalCase field names** (`[FromForm]` DTO). As JSON the server refuses every field ("required"); as FormData it binds everything. Nulls are omitted, booleans ride as the strings `true`/`false`, images attach as local files (a file that cannot be opened is skipped, not fatal). The PascalCase map lives at the top of `member_remote_data_source.dart:67` — keep it there.

**Envelope handling is local to this client** (`_decodeEnvelope`): an API-shaped body is trusted on its inner `statusCode`; anything else falls back to HTTP status, and ASP.NET problem+json surfaces its real fields. 401/403 read as `FailureKind.unauthorised`. Success by `isSuccess` and never demands non-null `data` — the checker commonly passes with no payload.

## Business rules & invariants

- **`Create` only follows a cleared `checker` run.** The two are separate calls on purpose; the form's submit button states this.
- **Dropdowns are optional, not blocking.** Offline, lists are empty; the officer skips the empty fields and the entry is **queued** (an offline member entry is possible because the payload is a plain map, unlike the sync-data tables).
- Dropdown option decoding is defensive (`value` string-or-number); nothing is invented, values only ever come off the wire; defaults leave fee fields empty when absent.
- Working date comes from `WorkingDateService.current`, never the device clock.
- Queued entries are listed in the Sync outbox under Members — **not drained** (no endpoint guarantees), counted separately via `awaitingEndpointCount` (F-05).

## Editing a queued member (TASK-003)

A member queued offline (waiting or failed) can be opened from the Sync screen's detail sheet: **Edit** pushes `/member-entry?outboxId=<id>`, and `MemberEntryScreen(outboxId:)` opens in edit mode.

- **Filled from the queue** by `MemberFormValues.fromPayload` — the exact inverse of `MemberEntryPayload.fromForm(...).toJson()` (round-trip tested). Lookup labels come from the dropdown data when it loads; offline the queued ids are kept and read "Kept — connect to change". Location names are recovered from the address line the payload carries, so they show offline too. Photos whose files the OS cleared are dropped with a notice.
- **The admission/transaction date stays the entry's own working date**, not today's.
- **Saving runs the normal flow** (checker → create): accepted → the queued entry is removed; retryable failure → the entry is updated **in place** (`SubmissionDao.replaceQueuedPayload`), never queued twice; rejection → the form stays open with the server's wording. An entry that started sending meanwhile is refused (`MemberQueueChangeRefused`).
- **The screen now submits through `SubmitMemberUsecase.submitJson`** for both new and edited members. It previously duplicated that checker → create → queue logic inline; the behaviour for a new member is unchanged.
- **Still open (TASK-003 §8 SP-1):** nothing sends a queued member automatically — the push drains collections only. Editing and saving is currently the only way a queued member reaches the server.

## Tests

- `features/member_entry/member_payload_test.dart`, `member_form_test.dart`.

## Vendor dependencies

- Blocker 2 — no standalone member-history / true upsert path; the only endpoint is Create.
- Blocker 3 — admission/permission checks not server-enforced.