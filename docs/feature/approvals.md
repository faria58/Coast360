# Approvals · #F-08

**Status: Blocked on vendor.** Routed so the shell is navigable and reviewable, but explicitly marked as blocked rather than faked. `lib/features/approvals/` is an empty scaffold; the stub is `AwaitingApiScreen` in the router.

## What exists today

`/approvals` (drawer destination, gated on `MobileFeature.approvals`) renders `AwaitingApiScreen` with the honest blocker text (`router.dart:170`):

> The approval workflow needs endpoints the API does not expose yet, and per-action permissions that login does not return — it sends only a `role_id` per module.

That's the whole feature today — by design, not by omission. No fake empty list, no placeholder that looks like a bug.

## Planned design (from `docs/in/COAST_MFI_Implementation_Plan.md`)

- **Route:** `/approvals` → approval list → record detail → action (approve/reject/review), with the working-date banner and offline-first rules like every other screen.
- **Data:** a server-owned `approvals` table pulled by the sync engine (Pattern: per-register snapshot like F-03, repurposed), so the officer can review pending approvals offline and actions queue to the outbox (F-05).
- **Permission model:** action buttons toggled by `ModuleAccess.can(MobileFeature.*)` — currently the login response ships only `role_id` per module, no per-action flags.

## Vendor dependencies (blockers that keep this stopped)

- Blocker 3 — **no per-action permission model in login**; `ModuleAccess` gates are visibility-only today (see F-01).
- Blocker 2 — no approval data endpoints in the collection at all.

## Tests

None — nothing to test yet. A real implementation must start with captured server payloads in `test/fixtures/` (see the F-03 readme rule).