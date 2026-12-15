# Location map · #F-09

**Status: Blocked on vendor.** Routed so the shell is navigable and reviewable, but explicitly marked as blocked rather than faked. `lib/features/location/` is an empty scaffold; the stub is `AwaitingApiScreen` in the router.

## What exists today

`/map` (drawer destination, gated on `MobileFeature.locationMap`) renders `AwaitingApiScreen` with the honest blocker text (`router.dart:183`):

> Latitude and longitude are null for every member and for 69 of 70 groups in the export, so there is nothing to plot yet.

One group in the snapshot carries coordinates — everything else is `null`. Nothing to plot, not an app bug.

## Planned design (from `docs/in/COAST_MFI_Implementation_Plan.md`)

- **Route:** `/map` → map view of the current register's groups/members, marker tap → mini sheet (group name, status, today's collection total, directions out to the officer's map app).
- **Data:** coordinates stored on the server-owned `groups`/`members` rows (add lat/lng columns in the Drift schema, M-11) and populated by the pull sync **once** the export carries them — the client never invents geometry.
- **Offline:** tile-less cost — cached tiles or a plain list fallback. The plan treats this as a low-priority map *bound to whatever coordinates actually arrive*, not a fresh geocoding feature.

## Vendor dependencies (blockers that keep this stopped)

- Blocker 4 — **coordinates absent from the export** for members and nearly all groups. Until the server records them, there is genuinely nothing to render.

## Tests

None — nothing to test yet. When coordinates land, the fixture `export_register_1.json` is the place to assert the new fields parse (see F-03).