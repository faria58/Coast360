# Feature briefs

Feature-wise documentation for the COAST MFI field app. Each brief answers, in about a page: what the officer gets, how the code is organised, which API surface it touches, and which rules must not be broken. Every claim is verified against the current tree — when a server document and the code disagree, **the server wins** (see `../out/COAST_MFI_API_Reference.md`).

## Feature index

| # | Brief | Scope | Status |
| --- | --- | --- | --- |
| F-01 | [authentication.md](authentication.md) | login, session restore, silent renewal, module scoping, logout | Live |
| F-02 | [dashboard.md](dashboard.md) | home tab: working date, today's total, upload pending, module grid | Live |
| F-03 | [sync_pull.md](sync_pull.md) | register discovery + per-register download, `replaceRegisterData` | Live |
| F-04 | [collection_sheet.md](collection_sheet.md) | registers → groups → daily sheet, offline save | Live |
| F-05 | [outbox_push.md](outbox_push.md) | durable queue, batch upload, idempotency, crash recovery | Live (route live, no successful POST yet) |
| F-06 | [member_entry.md](member_entry.md) | member registration form, dup-check, `member/Create` | Live & integrated |
| F-07 | [loan_proposal.md](loan_proposal.md) | proposal form + amount-band validation | Form live, queued only |
| F-08 | [approvals.md](approvals.md) | approval workflow | Blocked on vendor |
| F-09 | [location_map.md](location_map.md) | member/group map | Blocked on vendor |

## Cross-cutting modules

| # | Brief | Scope |
| --- | --- | --- |
| M-10 | [core_network.md](core_network.md) | three Dio clients, `callApi`, interceptors, token store, lenient JSON |
| M-11 | [core_database.md](core_database.md) | Drift schema, DAOs, indexes, `clearAllData` |
| M-12 | [l10n_branding.md](l10n_branding.md) | en/bn localisation, bundled font, palette, `AppDate` |

## Reading order

Start with F-05 (outbox) and F-03 (pull) — together they are the offline-first core every other feature is built around. F-01 (auth) explains the three Dio clients and the two-token signing-key split that underpins all network calls. The stubs F-08/F-09 document an absent backend, not a bug.

## Conventions

- Verification: current suite is **39 test files / 373 tests**, `flutter analyze` clean (06 Oct 2026, TASK-004).
- Blocker numbers referenced as `Blocker N` map to `../out/COAST_MFI_API_Blockers.md`.
- The API `statusCode` in the envelope, not the HTTP status, decides success; nothing here branches on transport codes.
- `../out/COAST_MFI_API_Reference.md` records exactly what the live server returns, per endpoint, verified 18 Sep 2026.