# COAST MFI Mobile App — Outstanding API Requirements

**To:** COAST Foundation / MFI system vendor
**From:** Md Riadul Islam, Flutter Application Developer
**Date:** 08 September 2026 · **Updated:** 18 September 2026, 06 October 2026
**Re:** Items required to complete the mobile application

---

## Summary

Development of the Android field-collection app is underway. `account/login` and `BulkProcess/Export` are fully integrated, and a Branch Accountant account can sign in and download complete register data for offline use.

**Update, 06 October — upload route confirmed live; field-officer blocker unchanged.**

- On **05 October** the data API (port 802) was down: every request returned IIS **"HTTP Error 500.30 – ASP.NET Core app failed to start"**, so no register could be downloaded. It was back on **06 October**. Please let us know if this recurs, and whether there is a status contact.
- A no-write probe (`POST collection/bulk` with an empty list) on 06 October confirmed the upload route accepts the app's token and request format, and answers in the standard envelope (item 1).
- **Item 1b is unchanged** (re-verified 06 October): Credit and Development Officers still receive no registers.
- Three new registers appeared for user 4899 — `15` "Reg-015 J", `18` "Reg098", `19` "reguuuu". **If these are test registers, please confirm** and name a member we may write one collection to (and how it will be reversed) — that would let the upload be proven without a separate test host (item 8).

**Update, 18 September — one item resolved, one new and more urgent.**

The collection upload routes have been deployed and item 1 is resolved — thank you. The app can be pointed at a real endpoint, and the per-item response shape is exactly what was needed.

But testing that on a real device surfaced **item 1b**, which now sits ahead of everything else: the register list returns `null` for the **Credit and Development Officer** role. That is the role this app is built for. A field officer signs in successfully and has nothing to collect against, while a Branch Accountant at the same branch lists five registers. The app cannot be field-tested by its intended user until this is fixed.

Member registration and loan proposal still have no endpoints at all, and the approval workflow still has no permission model, so three of the eight contracted feature areas remain unbuildable. This document lists exactly what is needed, with the evidence for each.

Findings were verified against `https://upakul.coastbd.net` on 07–08 and 18 September 2026, across four accounts spanning two branches and two roles — 4899 (office 93, Branch Accountant), 4202 (office 99, Branch Accountant), 7700 and 6613 (office 99, Credit and Development Officer).

A full endpoint-by-endpoint record of what the server actually returns, with complete response bodies, is in [COAST_MFI_API_Reference.md](COAST_MFI_API_Reference.md).

Per Section 9 of the approved proposal, the delivery timeline extends by the time taken to resolve these items.

---

## 1. ~~Collection upload route~~ — RESOLVED 18 Sep 2026

**The routes are deployed.** `GET /api/v1/collection/bulk` now returns 405 Method Not Allowed and `GET /api/v1/collection/single` returns 400 "A non-empty request body is required" — both were flat 404s on 07 Sep. The updated spec also confirms `/single` is the live-collection endpoint, answering the former TBD.

Critically, the response is **per item** — `[{ memberId, Message, statuscode }]` — which is what item 7 below asked for and what lets the app report partial success honestly. *(06 Oct: observed to arrive inside the standard envelope, as `data`, rather than as a bare array — `{"statusCode":200,"message":"","data":[]}` for an empty batch. The app already reads the envelope.)*

**Update 06 Oct 2026 — the first real uploads, and why none can succeed yet.** Three POSTs for one collection (member 254, office 93):

1. `"transactionDate": "06/10/2026"` (spec's `MM/dd/yyyy`) → **400**, not convertible to `DateTime`. Fixed in the app: ISO 8601.
2. `"compulsorySavingCollectionAmount": 1000.0` → **400**, not convertible to `Int32`. Fixed in the app: whole-taka integers.
3. Date `2026-06-10T00:00:00` (office 93's current date, per your own export) → **406 "Transaction date not match."**

The third is not something the app can fix. The **login token** — the only token port 802 accepts — has an **empty `TransactionDate` claim**. The Micro Finance module token has `TransactionDate: 10-Jun-2026`, but port 802 rejects it (401 "The signature key was not found"). If the upload compares the body's date with the token's claim, no token can ever pass. **Needed:** either compare against the office's transaction date from the database, or accept the module-scoped token on port 802, or include `TransactionDate` in the login token. Please also confirm the three rejected requests wrote nothing.

Two things still outstanding on this item:

1. **A test environment.** No successful POST has been made, because the only host available is live production and a POST writes real collection records against real members. See item 8.
2. ~~**The `transactionDate` format.**~~ *Answered by the server on 06 Oct 2026:* `MM/dd/yyyy` is refused (400, not convertible to `DateTime`). The app now sends ISO 8601 (`2026-10-06T00:00:00`). Please confirm that is the intended format, and that the refused request (member 254, office 93) created no record.

Also worth correcting at source: the success response uses three different casing conventions in one object — `memberId`, `Message`, `statuscode`. Note that `statuscode` here is *not* the `statusCode` used by the envelope elsewhere.

<details>
<summary>Original blocker text</summary>

### 1. Collection upload route — BLOCKING Milestone 2

All three documented paths return **404** on port 802, for both GET and POST:

| Path | Result |
| --- | --- |
| `/api/v1/collection/bulk` | 404 |
| `/api/v1/collection/single` | 404 |
| Live collection (Regular/Irregular) | No URL was ever supplied |

Casing variants (`Collection/Bulk`, `collection/Bulk`) and alternates under `BulkProcess/` (`Import`, `Upload`, `Save`, `Collection`) were also tried — all 404. Neither port exposes Swagger or any route listing, so the correct path cannot be discovered from the server.

**Consequence:** field officers can record collections offline, but nothing can reach the server. The app currently holds this work in a durable local queue.

**Needed:**
1. The correct URL and HTTP method.
2. Confirmation of the request body. The structure we hold is transcribed from the written spec and has never been validated:
   ```json
   [{ "officeId": 1, "groupId": 1, "memberId": 1, "transactionDate": "08/03/2026",
      "collectionType": "R", "sourceBy": "M",
      "compulsorySavingSummaryId": 0, "compulsorySavingCollectionAmount": 0, "compulsorySavingRefund": 0,
      "volunteerSavingSummaryId": 0, "volunteerSavingCollectionAmount": 0, "volunteerSavingRefund": 0,
      "loan": [{ "loanSummaryId": 0, "loanCollectionAmount": 0, "loanRebateAmount": 0 }],
      "dps":  [{ "dpsSummaryId": 0,  "dpsCollectionAmount": 0,  "dpsRefund": 0 }],
      "fdr":  [{ "fdrSummaryId": 0,  "fdrCollectionAmount": 0,  "fdrRefund": 0 }] }]
   ```
   Specifically: are the field names correct, is `MM/dd/yyyy` the expected date format, and is `sourceBy: "M"` the right value for mobile?
3. The success and error response shape.
4. **Duplicate protection.** A field officer works on an unreliable connection, so an upload will sometimes time out *after* the server has already recorded it. Without a server-side idempotency key or a duplicate check, a retry will post the same cash collection twice. Please confirm how the server prevents this, or accept a client-generated unique key per transaction.

---

</details>

## 1b. The register list is withheld from field officers — BLOCKING field testing

Raised 18 September, and narrowed the same day across four accounts. The first report guessed at an unprovisioned account; it is not that. **`BulkProcess/Export` returns `registers: null` for the Credit and Development Officer role**, while serving the same branch's Branch Accountant correctly.

| User | Office | Designation | `registers` |
| --- | --- | --- | --- |
| 4899 | 93 — Sonarpara | Branch Accountant | `[1, 2, 3, 4, 7]` |
| 4202 | **99 — Ramu** | Branch Accountant | `[10, 11, 12, 13, 14]` |
| 7700 | **99 — Ramu** | Credit and Development Officer | **`null`** |
| 6613 | **99 — Ramu** | Credit and Development Officer | **`null`** |

Two controls rule out the obvious explanations:

- **Not the office.** All three Ramu accounts sit at office 99. One lists five registers; two list none.
- **Not the data, or permission on it.** Asked directly for `?registerId=10`, **all three Ramu accounts receive identical contents** — 23 groups, 274 members, first group `414037 - Maloty`. The export endpoint authorises every one of them. Only the list endpoint withholds.

So a single endpoint resolves registers by role, and the role it excludes is the field officer.

**Why this blocks delivery.** The documented sync flow is "call the list, then fetch each id it returns" — designed that way precisely because register ids are non-contiguous and cannot be guessed. For a Credit and Development Officer that flow returns nothing, so the app has no registers to sync. Meanwhile the role the endpoint *does* serve, Branch Accountant, is a back-office role with no use for a field-collection app. The application cannot be tested by its intended user.

**Needed:** the register list resolved for the Credit and Development Officer role, at every branch. Please also confirm whether other field roles are affected — we can see four accounts across two roles.

**Re-verified 06 October 2026 — unchanged.** 4202 lists `[10, 11, 12, 13, 14]`; 7700 and 6613 still receive `null`.

**Interim measure in the app.** Rather than strand an officer, the sync screen lets them enter a register number by hand, fetched directly by id. Deliberately not a scan — probing a range would mean dozens of requests of up to ~664 KB each on mobile data — and an id returning no members is reported and not saved, so a typo cannot leave a phantom register behind. This is a workaround for a server defect, not a design worth keeping.

---

## 2. Member Entry and Loan Proposal endpoints — BLOCKING Milestone 1

Neither feature has any endpoint in the supplied API collection — not for submission, and not for the cascading location lookups (division / district / upazila / union) the member form requires.

Both screens are being built and will capture data offline, but they have nowhere to submit to.

**Needed:** submission endpoints and request/response schemas for member registration and loan proposal, plus the location lookup endpoints.

---

## 3. Action-level permissions — BLOCKING Milestone 3

`account/login` returns a role per module and nothing finer:

```json
"modules": [
  { "module_id": 4, "role_id": "27", "module_name": "Micro Finance", "url": "mf" },
  { "module_id": 6, "role_id": "22,31", "module_name": "Accounts", "url": "ac" }
]
```

There are no Add / Edit / View / Approve flags anywhere in the response. The contracted approval workflow (Checker → Approval → Disburse, plus Grace Period and Welfare Fund) is **role-based by definition** — each step must be visible only to the authorised role — and that cannot be implemented from a module-level role alone.

Building it without this would mean showing an Approve button to officers the server will then reject.

**Needed:** either per-module action permissions in the login response, or an endpoint returning the current user's permitted actions. Also required: the approval workflow endpoints themselves, and the notification/FCM registration endpoint.

---

## 4. Member and group coordinates — BLOCKING Milestone 4

Across all five registers (1,543 members, 70 groups):

- `latitude` / `longitude` are **null for every one of the 1,543 members**
- 69 of 70 groups are also null
- The single exception, group 81, returns `{"longitude": "19", "latitude": "21"}` — and longitude 19 is in central Africa, not Bangladesh (which spans roughly lat 20.5–26.7, lon 88.0–92.7), so this is placeholder data

The contracted map with Member / Group / Office / Staff pins has no data to plot.

**Needed:** confirmation of whether coordinates are captured anywhere in the system, and if so how the app should obtain them. If they are meant to be captured *by* the mobile app during member registration, that changes the design and depends on item 2 above.

---

## 5. Data type inconsistencies — please review

The API returns the same logical value as different JSON types, sometimes within a single response. The app now handles all known cases defensively, but these are worth correcting at source as they will affect any client:

| Location | Issue |
| --- | --- |
| `login → personal.userId` | Sent as string `"4899"`, while `employeeId` (`605`) and `office_id` (`93`) alongside it are numbers |
| `login → modules[].role_id` | Sent as string; and as a **comma-separated list** for Accounts: `"22,31"` |
| `Export → groups[].latitude/longitude` | Sent as quoted strings `"21"` / `"19"` for group 81, null elsewhere |

The first of these initially prevented sign-in entirely.

---

## 6. Incremental export — data cost in the field

`BulkProcess/Export` accepts only `registerId`. There is no `since` / `modifiedAfter` parameter, no `ETag`, and no `Last-Modified` support, so **every sync transfers the complete snapshot whether or not anything changed** — roughly 664 KB per register, 3.3 MB for all five.

Field officers sync daily on mobile data in rural areas. Most of that traffic is re-sending data the device already holds.

The app already limits this as far as the current API allows: registers can be refreshed individually, so an officer working one branch pulls one register instead of five. Beyond that, the saving has to come from the server.

**Requested, in order of value:**
1. A `modifiedSince` parameter returning only rows changed since a given timestamp.
2. Failing that, standard HTTP conditional requests — honour `If-None-Match` / `If-Modified-Since` and return `304 Not Modified`. This alone would eliminate the transfer on days when a register has not changed.
3. Gzip on the response, if not already enabled.

Note this is a data-cost issue, not a correctness one: the app replaces each register's snapshot wholesale on sync, which is deliberate — a member removed from a register upstream must disappear from the device, or an officer would keep collecting from someone no longer on it. Recorded collections and the upload queue are never touched by a sync.

---

## 7. Concurrent changes — who arbitrates?

The app works from a downloaded snapshot while the server keeps changing underneath it. Three situations will occur in normal operation, and the device cannot resolve any of them because it does not know what changed:

1. **A payment posted elsewhere.** A member pays at the branch counter, or another officer collects from them, after this device synced. The officer collects against a due that is already wrong.
2. **A stale `loanSummaryId`.** A loan is rescheduled, closed or re-disbursed server-side after the sync. The upload then references a summary id that no longer applies.
3. **The same member collected twice on one day** — by a substitute officer, a supervisor, or the same officer on a second device.

The app narrows the window and never loses the officer's record: it reports how old each register's data is on the collection screen, prompts a refresh once an upload has been accepted, keeps every entry with a stable idempotency key, and leaves rejected entries visible with the server's reason rather than discarding them.

**Beyond that the server has to arbitrate, and to do so it must tell the client what happened.**

✅ **Per-item results — provided.** The 18 September spec returns `[{ memberId, Message, statuscode }]`, one entry per transaction. This was the item that mattered most, and it closes the worst of the problem: a batch of 25 with three rejections can now be reported accurately instead of being marked wholly delivered or wholly failed. Thank you.

Still needed:

1. **Server-side duplicate detection**, keyed on `(memberId, transactionDate)` or on a client-supplied idempotency key. This matters twice over here: the second submission may come from a *different device*, so the client-side key the app already carries cannot catch it.
2. **Defined behaviour for a stale `loanSummaryId`** — is it rejected, or silently applied to the replacement loan? A distinct error code would let the app tell the officer to refresh and re-record rather than showing a generic failure.
3. **The meaning of `statuscode` values** beyond 200. Reason codes are what let the app turn a rejection into an instruction the officer can act on, rather than passing through a raw server message.
4. **Confirmation of the business rule**: may a member be collected from more than once in a day, by any officer? If not, the server should enforce it; if so, the app must not treat the second as a duplicate.

Item 1 is now the important one — without duplicate detection an upload that times out after the server committed it will post the same cash twice on retry, and no client-side measure can prevent that across devices.

---

## 8. Test environment

No staging or test host has been provided. All development and verification to date has run against **live production**, which is not appropriate once the app begins writing data.

**Needed:** a test host and test credentials, before upload endpoints are integrated.

*(06 Oct 2026)* The most that can be proven without one has been: an empty-list POST to `collection/bulk` returns 200, so the route, the token and the body format are accepted. Whether a **real transaction** is accepted — field names, `MM/dd/yyyy` dates, amounts with paisa — cannot be shown without writing to production. A named test member in a test register, with an agreed reversal, would be an acceptable alternative to a full test host.

---

## 9. Minor clarifications

1. **Two tokens.** `login` returns both `refreshToken` (named `token` until 04 Oct 2026) and `authToken` — identical JWT payloads with different `jti` values. Which is canonical, and what is the second one for? The app uses `refreshToken`.
2. **Token lifetime.** Observed at 3h20m, shorter than a working shift. The app re-authenticates silently with stored credentials. Is there a refresh endpoint that would avoid storing the password on the device?
3. **Register naming.** `registerId: 7` is named "Reg-05". Confirmed handled, but worth flagging as it will mislead anyone assuming the name encodes the id.

---

## Impact summary

| Milestone | Contracted | Status |
| --- | --- | --- |
| 1 — Foundation, Member Entry, Loan Proposal | Week 1–2 | Auth complete. Forms built and capturing offline; **no submit endpoint** (item 2) |
| 2 — Offline Mode + Collection | Week 3–4 | Complete client-side. Upload route now live, but **unverifiable without a test environment** (item 8), and **untestable by a field officer** (item 1b) |
| 3 — Notification & Approval | Week 5–6 | **Fully blocked** — no endpoints, no permission model (item 3) |
| 4 — Location Tracking | Week 7 | **Fully blocked** — no coordinate data (item 4) |

**In priority order:**

1. **Item 1b** — the register list for field officers. Nothing can be validated on a real device until this is fixed, including the upload work just delivered.
2. **Item 8** — a test environment, so an upload can be proven without writing real collections to production.
3. **Items 2 and 3** — the missing endpoints and permission model that block Milestones 1 and 3 outright.

Please advise on expected timing for each so the delivery schedule can be updated accordingly.
