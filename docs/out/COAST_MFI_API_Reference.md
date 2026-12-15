# COAST MFI API — Reference

**Host:** `https://upakul.coastbd.net`
**Last verified:** 06 October 2026, against live — register list (four accounts) and a collection-upload probe. Sections not marked otherwise were last verified 18 September 2026.

Everything here was checked against the running server, not transcribed from a spec. Where the two disagree, this document follows the server and says so. Anything unverified is labelled.

Verified with four accounts across two branches and two roles. The role turns out to matter — see §3:

| User | Office | Designation |
| --- | --- | --- |
| 4899 | 93 — Sonarpara | Branch Accountant |
| 4202 | 99 — Ramu | Branch Accountant |
| 7700 | 99 — Ramu | Credit and Development Officer |
| 6613 | 99 — Ramu | Credit and Development Officer |

---

## 1. Before anything else

### Two ports, strictly separated

| API | Port | Base |
| --- | --- | --- |
| Auth | **800** | `https://upakul.coastbd.net:800/api/v1/` |
| Data / Collection | **802** | `https://upakul.coastbd.net:802/api/v1/` |

Neither serves the other's routes. A request sent to the wrong port returns **404** — identical to a route that does not exist — so a misrouted call looks exactly like a missing endpoint. Bind two separate HTTP clients rather than switching a base URL at call sites. (Re-checked 06 Oct 2026: `BulkProcess/Export` and `collection/*` on port 800 are 404 with an empty body, exactly like an invented route.)

### Outage, 05–06 Oct 2026

On 05 Oct 2026 **every request to port 802** — any route, with the login token, the module token or no token at all — returned **HTTP 500 with an IIS HTML page titled "HTTP Error 500.30 – ASP.NET Core app failed to start"**. That is the hosting server reporting that the API process never started, not an API error; no envelope is returned. Port 800 (login) kept working throughout. By 06 Oct 2026 port 802 answered normally again.

A client should treat an HTML body on these ports as "server down", not try to parse it as an envelope.

### The HTTP status code is not reliable

Most responses wrap the result in an envelope:

```json
{ "statusCode": 200, "message": "", "data": { } }
```

**Decide success from `statusCode` inside the body, never from the HTTP status.** A wrong password returns **HTTP 404** with `statusCode: 404` and `message: "Wrong password."` — a client that throws on non-2xx discards the only place the real reason appears, and cannot tell a bad password from a missing route.

### But two response shapes exist

Framework-level validation bypasses the envelope entirely and returns ASP.NET ProblemDetails:

Verbatim, from `GET /collection/single`:

```json
{
  "title": "Validation failed: ",
  "status": 400,
  "errors": {
    "": [
      "A non-empty request body is required."
    ]
  }
}
```

`GET /collection/single` returns this. A client that only understands the envelope will read it as an unexplained failure and lose the message. Check for `statusCode` first; fall back to `title`/`errors`.

### TLS

The certificate chain is valid: `*.coastbd.net` → Sectigo Public Server Authentication CA DV R36 → Sectigo Public Server Authentication Root R46. Leaf expires **26 Feb 2027**.

Do **not** disable certificate verification to make a client work. R46 is a 2021-era root; if a client rejects the chain, that client's CA store is stale. Point it at a current bundle instead, and test on the oldest Android handset in the fleet.

---

## 2. Authentication

### `POST :800/api/v1/account/login`

```json
{ "userId": "4899", "password": "..." }
```

> **Changed 04 Oct 2026.** `data.token` is now **`data.refreshToken`** (same JWT, claim `token_type: refresh`, still 3h20m, still the data API's bearer), and `data` gained `notification: {count, summary}`. Clients reading `token` get nothing and cannot sign in. The capture below predates the rename; the current one is `test/fixtures/login_response.json`.

**Verified 18 Sep 2026 — 200.** Complete response for user 4899, verbatim except the two JWTs:

```json
{
  "statusCode": 200,
  "message": "",
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.<payload>.<signature>",
    "authToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.<payload>.<signature>",
    "modules": [
      {
        "module_id": 1,
        "role_id": "18",
        "role_short_code": null,
        "module_name": "Administration",
        "secend_div_class": "bg-primary",
        "icon_class": "fab fa-autoprefixer",
        "title": "Administration & Security",
        "url": "adm",
        "display_order": 1
      },
      {
        "module_id": 2,
        "role_id": "19",
        "role_short_code": null,
        "module_name": "Global Setup",
        "secend_div_class": "bg-secondary",
        "icon_class": "fas fa-globe",
        "title": "Global Setup",
        "url": "gs",
        "display_order": 2
      },
      {
        "module_id": 3,
        "role_id": "20",
        "role_short_code": null,
        "module_name": "Human Resources",
        "secend_div_class": "bg-success",
        "icon_class": "fa fa-users",
        "title": "Human Resources Management System",
        "url": "hr",
        "display_order": 3
      },
      {
        "module_id": 4,
        "role_id": "27",
        "role_short_code": null,
        "module_name": "Micro Finance",
        "secend_div_class": "bg-warning",
        "icon_class": "fa fa-university ",
        "title": "Micro Finance Management System",
        "url": "mf",
        "display_order": 4
      },
      {
        "module_id": 6,
        "role_id": "22,31",
        "role_short_code": null,
        "module_name": "Accounts",
        "secend_div_class": "bg-info",
        "icon_class": "fa-brands fa-accusoft",
        "title": "Accounts Management system",
        "url": "ac",
        "display_order": 6
      }
    ],
    "personal": {
      "userId": "4899",
      "employeeId": 605,
      "office_type_id": 6,
      "office_type": "Branch",
      "emp_code": "4899",
      "emp_name": "Omer Faruk ",
      "office_id": 93,
      "office_name": "204420 - Sonarpara",
      "email": "sonarpara@coastbd.net",
      "department": "Micro Finance Program",
      "designation": "Branch Accountant",
      "image_url": ""
    },
    "isPrivilegedUser": false
  }
}
```

**Wrong password** — note this is HTTP **404**, not 401:

```json
{
  "statusCode": 404,
  "message": "Wrong password.",
  "data": null
}
```

**Missing, malformed, empty or expired token** on port 802 — HTTP **401** with an empty body:

```
(empty body)
```

**Using the token.** Send `Authorization: Bearer <token>` on every port-802 request. A raw `Token: <token>` header returns 401. Any missing, malformed, empty **or expired** token returns **401** — the server never degrades to an empty success, which makes an auth failure easy to detect.

**Lifetime is 3h20m**, shorter than a working shift. There is no refresh endpoint; renewal means logging in again.

**`authToken`** is a second JWT with an identical payload and a different `jti`. Its purpose is unconfirmed — use `token`.

### Type inconsistencies in this response

These are the ones that break a naive client, and they occur **within a single object**:

| Field | Sent as | Beside it |
| --- | --- | --- |
| `personal.userId` | string `"4899"` | `employeeId` is number `605` |
| `modules[].role_id` | string `"18"` | `module_id` is number `1` |
| `modules[].role_id` | **comma-separated list** `"22,31"` for Accounts | — |

Decode every numeric field leniently. `role_id` is a **set**, not a scalar — reading it as one integer silently drops the officer's second role on that module.

### `POST :800/api/v1/account/RefreshTokenWithModuleMenu`

Exchanges the login token for a module-scoped JWT (`Moduleid`, `ModuleRoleid`, `TransactionDate` claims) — the only token the `member/*` endpoints accept.

**Verified 04 Oct 2026 — 200**, with the contract changed from the earlier `GET`:

```http
POST /api/v1/account/RefreshTokenWithModuleMenu
Authorization: Bearer <login refreshToken>
Content-Type: application/json

{ "moduleId": 4, "roleId": "27", "token": "<login refreshToken>" }
```

| Variation | Result |
| --- | --- |
| `GET` with query parameters (the old contract) | **405**, `Allow: POST` |
| `POST` with query parameters, no body | 415 |
| `roleId` as a number | **400** — "could not be converted to System.String" |
| `authToken` as the bearer | 401, empty body |
| `refreshToken` instead of `token` in the body | 401 "Valid token is required" |

Response `data`: `refreshToken` (the scoped JWT), `transactionDate` (`dd-MMM-yyyy`, e.g. `10-Jun-2026`), `modules`, `menus`, `notification`, and `accessToken` / `authToken` / `personal` all `null`. The scoped token was confirmed against `GET member/getAllDropDownData` (200), where the unscoped login token gets 401. Full capture: `test/fixtures/module_refresh_response.json`.

### What is *not* in this response

`modules[]` carries a `role_id` per module and nothing finer. There are **no Add / Edit / View / Approve flags anywhere**. Any role-based approval workflow needs permissions this response does not provide.

One field here is worth more than it looks: **`personal.designation`** predicts whether the register list will work at all. "Branch Accountant" gets registers; "Credit and Development Officer" gets `null` — see §3. It is the only signal in the response that this is about to happen.

---

## 3. Offline export

### `GET :802/api/v1/BulkProcess/Export` — register list

No parameters. **Verified 18 Sep 2026 — 200, ~345 bytes.**

Returns **only** `registers[]`; `components`, `purposes`, `groups`, `members` and `transactionDate` all come back `null`. This is a discovery call, not an unfiltered export — treating its response as a full export would wipe local data on every sync.

Complete response, verbatim:

```json
{
  "statusCode": 200,
  "message": "",
  "data": {
    "transactionDate": null,
    "components": null,
    "purposes": null,
    "groups": null,
    "members": null,
    "registers": [
      {
        "registerId": 1,
        "registerName": "Reg-01"
      },
      {
        "registerId": 2,
        "registerName": "Reg-02"
      },
      {
        "registerId": 3,
        "registerName": "Reg-03"
      },
      {
        "registerId": 4,
        "registerName": "Reg-04"
      },
      {
        "registerId": 7,
        "registerName": "Reg-05"
      }
    ]
  }
}
```

**Register ids are not contiguous, and names do not encode them.** User 4899 returns `1, 2, 3, 4, 7` — and `registerId: 7` is named **"Reg-05"**. Never iterate `1..n`, and never derive one from the other.

**Update 06 Oct 2026:** user 4899 now lists **eight** registers — `1, 2, 3, 4, 7` plus **`15` "Reg-015 J", `18` "Reg098", `19` "reguuuu"**. The three new ones appeared after 18 Sep; their names suggest test registers, which is **unconfirmed**. The list response is now ~592 bytes.

> ### ⚠️ Known defect — the list is empty for field officers
>
> **This endpoint returns `registers: null` for the Credit and Development Officer role.** Verified across four accounts on 18 Sep 2026:
>
> | User | Office | Designation | `registers` |
> | --- | --- | --- | --- |
> | 4899 | 93 — Sonarpara | Branch Accountant | `[1, 2, 3, 4, 7]` |
> | 4202 | **99 — Ramu** | Branch Accountant | `[10, 11, 12, 13, 14]` |
> | 7700 | **99 — Ramu** | Credit and Development Officer | **`null`** |
> | 6613 | **99 — Ramu** | Credit and Development Officer | **`null`** |
>
> It is not the office. 4202, 7700 and 6613 are all at office 99, and 4202 lists registers 10–14 while the other two get nothing.
>
> It is not the data, either. Asked directly for `?registerId=10`, **all three Ramu accounts receive identical contents** — 23 groups and 274 members, same first group `414037 - Maloty`. The export endpoint serves every one of them; only the list endpoint withholds.
>
> So the discrimination is by **role**, in this one endpoint. The practical effect is that the documented sync flow — call the list, then fetch each id it returns — yields nothing for precisely the role a field-collection app exists for, while the back-office role it does serve has no use for a mobile app.
>
> **Re-verified 06 Oct 2026 — unchanged.** 4202 still lists `[10, 11, 12, 13, 14]`; 7700 and 6613 still get `null`.
>
> Raised as blocker 1b. Until it is fixed a client cannot discover its own registers and must be told them.

### `GET :802/api/v1/BulkProcess/Export?registerId={id}` — full snapshot

**Verified 18 Sep 2026 — 200.** For `registerId=1`: **664,376 bytes** (~664 KB, 648 KiB) in about 2 seconds.

`data` contains `transactionDate`, `components[]`, `purposes[]`, `groups[]`, `members[]`, and `registers: null`.

The envelope, with array sizes standing in for their contents:

```json
{
  "statusCode": 200,
  "message": "",
  "data": {
    "transactionDate": "2026-06-10T00:00:00",
    "components": "[ 22 items ]",
    "purposes": "[ 131 items ]",
    "groups": "[ 15 items ]",
    "members": "[ 418 items ]",
    "registers": null
  }
}
```

A complete **member**, every field as the server sends it. This one carries the most loans and reports in the register:

```json
{
  "memberId": 514,
  "groupId": 24,
  "memberCode": "03120",
  "memberName": "Rina Akter",
  "contactNoOwn": "01870560876",
  "presentAddress": "Jomma Para,Petaner Bari ta somiti Bosa.Sobapotir",
  "longitude": null,
  "latitude": null,
  "showingComponentId": null,
  "generalSaving": {
    "compulsorySummaryId": 343,
    "compulsoryAmount": 217,
    "voluntarySummaryId": 344,
    "voluntaryAmount": 20
  },
  "loans": [
    {
      "summaryId": 13,
      "loanComponentId": 3,
      "component": "G - 282.1 - Agrosor-TI46I7D",
      "due": 6694.87,
      "target": null,
      "realizableAmount": null
    },
    {
      "summaryId": 46,
      "loanComponentId": 20,
      "component": "Sup-2 - Stimulus Loan",
      "due": 34731.7,
      "target": null,
      "realizableAmount": null
    }
  ],
  "termSavings": [],
  "reports": [
    {
      "date": "2025-10-11T00:00:00",
      "receipt": 17,
      "payment": 0,
      "loanNo": null,
      "disburseDate": null,
      "disbursePrinciple": null,
      "disburseServiceCharge": null,
      "principalRepayment": 0,
      "serviceChargeRepayment": 0,
      "installment": 0,
      "principalAmount": 0.0,
      "serviceCharge": 0.0
    },
    {
      "date": "2026-04-22T00:00:00",
      "receipt": 220,
      "payment": 0,
      "loanNo": null,
      "disburseDate": null,
      "disbursePrinciple": null,
      "disburseServiceCharge": null,
      "principalRepayment": 0,
      "serviceChargeRepayment": 0,
      "installment": 0,
      "principalAmount": 0.0,
      "serviceCharge": 0.0
    }
  ]
}
```

A complete **loan component** — the `minimumLimit`/`maximumLimit` pair is what a loan proposal validates against:

```json
{
  "componentId": 1,
  "componentName": "Jagoron-TI46I7D",
  "paymentFrequency": "W",
  "minimumLimit": 30000,
  "maximumLimit": 99000,
  "loanType": "G"
}
```

A complete **purpose** and **group**:

```json
{
  "purposeId": 16,
  "purposeName": "01-01 - Bussiness"
}
```

```json
{
  "groupId": 12,
  "groupName": "00012 - Nil Dariya",
  "longitude": null,
  "latitude": null
}
```

### The awkward records, verbatim

A **loan the member has overpaid** — `due` is negative, which is a credit, not something to collect:

```json
{
  "summaryId": 1178,
  "loanComponentId": 1,
  "component": "G - 275.1 - Jagoron-TI46I7D",
  "due": -2000,
  "target": null,
  "realizableAmount": 7688.92
}
```

The **one group in 70 that has coordinates**, and it sends them as *quoted strings* while every other group sends `null`. A plain numeric cast throws here and aborts the whole register's sync:

```json
{
  "groupId": 81,
  "groupName": "082 - SNP-1",
  "longitude": "19",
  "latitude": "21"
}
```

A **member with no `generalSaving` at all** — one of 418, so the savings fields must be nullable:

```json
{
  "memberId": 1466,
  "groupId": 47,
  "memberCode": "20442005463",
  "memberName": "SHAHAB UDDIN",
  "contactNoOwn": "01834056307",
  "presentAddress": "Sahabuddin ar bari",
  "longitude": null,
  "latitude": null,
  "showingComponentId": null,
  "generalSaving": null,
  "loans": [],
  "termSavings": [],
  "reports": []
}
```

`paymentFrequency` ∈ `W, M, B, S` · `loanType` ∈ `G` (group), `P` (personal).

### Behaviours that matter when consuming this

| Observation | Consequence |
| --- | --- |
| An **unknown `registerId` returns 200 with empty collections**, not an error | A typo is indistinguishable from an empty branch. Never let an empty result overwrite good local data. |
| **`due` is always present; `target` is null for 95% of loans and `realizableAmount` for 82%** | `due` is the only figure safe to drive a collection from. |
| **`due` can be negative** — one member sits at `-2000` | That is an overpayment credit, not something to collect. Exclude it from any total owed. |
| **`generalSaving` can be null** (1 member in 418) | Savings fields must be nullable. |
| **`termSavings[]` is empty for every member in every register** | The DPS/FDR shape has never been observed. |
| **`latitude`/`longitude` are null for all 1,543 members and 69 of 70 groups** | The one exception, group 81, sends `{"longitude": "19", "latitude": "21"}` — **as quoted strings**, and longitude 19 is in central Africa. A plain numeric cast throws and aborts the whole register's sync. |
| **No delta support** — no `since`, no ETag, no `If-Modified-Since` | Every pull transfers the full ~664 KB per register regardless of whether anything changed. Five registers is ~3.3 MB of an officer's mobile data per sync. |

Live totals across all five registers of user 4899: **70 groups, 1,543 members, 1,271 loans, 20,383 report rows.** No member appears in more than one register.

---

## 4. Collection upload

Both routes were **404 on 07 Sep 2026 and are deployed as of 18 Sep 2026**, confirmed by a read-only probe:

| Probe | Result | Meaning |
| --- | --- | --- |
| `GET /collection/bulk` | **405** Method Not Allowed | Route exists, POST only |
| `GET /collection/single` | **400** "A non-empty request body is required" | Route exists, wants a body |
| `POST /collection/bulk`, body `[]`, login token *(06 Oct 2026)* | **200** `{"statusCode":200,"message":"","data":[]}` | Route live; accepts the login token (`refreshToken`) as bearer; accepts a JSON array; answers in the **standard envelope** |
| `POST /collection/bulk`, body `[]`, no token *(06 Oct 2026)* | **401**, empty body | The 200 above really did validate the token |

The empty-list POST writes nothing — it contains no transactions — and is the only POST made to these routes so far.

> **Neither has been exercised with a real transaction.** Only production is available, and a POST with a transaction writes real collection records against real members. The request fields below come from the vendor's 18 Sep spec, not from observed behaviour. The 06 Oct empty-list probe confirms the route, the auth and the envelope — not the fields.

### `POST :802/api/v1/collection/bulk`

Body is an **array** of transactions.

### `POST :802/api/v1/collection/single`

Body is a **single object** — the same shape unwrapped. This is the live-collection endpoint; Regular and Irregular are distinguished by `collectionType`.

```json
{
  "officeId": 93, "groupId": 24, "memberId": 514,
  "transactionDate": "08/03/2026",
  "collectionType": "R",
  "sourceBy": "M",
  "compulsorySavingSummaryId": 343,
  "compulsorySavingCollectionAmount": 217,
  "compulsorySavingRefund": 0,
  "volunteerSavingSummaryId": 344,
  "volunteerSavingCollectionAmount": 20,
  "volunteerSavingRefund": 0,
  "loan": [ { "loanSummaryId": 13, "loanCollectionAmount": 500,
              "loanRebateAmount": 0 } ],
  "dps":  [ { "dpsSummaryId": 0, "dpsCollectionAmount": 0, "dpsRefund": 0 } ],
  "fdr":  [ { "fdrSummaryId": 0, "fdrCollectionAmount": 0, "fdrRefund": 0 } ]
}
```

- `sourceBy` is `"M"` for the mobile app.
- Note the spec's spelling: **`volunteerSaving…`**, where the export calls the same thing `voluntary`.
- Send `loan` / `dps` / `fdr` as empty arrays when they do not apply. A row of zeroes may post a null transaction.
- The summary ids come from the export: `generalSaving.compulsorySummaryId`, `generalSaving.voluntarySummaryId`, `loans[].summaryId`.

### Response — per item, inside the envelope

**Corrected 06 Oct 2026.** The response is **not** a bare array: it is the standard envelope with the per-item array in `data`. Observed for an empty batch:

```json
{ "statusCode": 200, "message": "", "data": [] }
```

So for a real batch, per the vendor's spec, expect:

```json
{ "statusCode": 200, "message": "",
  "data": [ { "memberId": 514, "Message": "...", "statuscode": 200 } ] }
```

The item shape inside `data` is still **from the spec, unobserved** — no transaction has been sent.

Per-item results are what make partial success reportable: a batch of 25 with three duplicates can be told apart from a batch that wholly failed.

⚠️ **Three casing conventions in one object** — `memberId` camelCase, `Message` capitalised, `statuscode` all lowercase. That `statuscode` is **not** the `statusCode` the envelope uses elsewhere. Decode all three leniently.

### Still unconfirmed

1. ~~**`transactionDate` format.**~~ **Settled 06 Oct 2026 by the first real POST** (member 254, office 93, one transaction): `"transactionDate": "06/10/2026"` (the spec's `MM/dd/yyyy`) was refused with **HTTP 400, `application/problem+json`**:

   ```json
   { "title": "Validation failed: $[0].transactionDate", "status": 400,
     "errors": { "$[0].transactionDate": [
       "The JSON value could not be converted to System.Nullable`1[System.DateTime]. Path: $[0].transactionDate | LineNumber: 0 | BytePositionInLine: 74." ] } }
   ```

   **Amounts, same day:** the next POST (ISO date) was refused with `$[0].compulsorySavingCollectionAmount: could not be converted to System.Nullable`1[System.Int32]` — the app sent `1000.0`. **Amounts are whole-taka JSON integers**; the app now sends `1000` and its collection form takes whole taka only.

   **Then a business rule, same day:** with date and amounts binding, the server answered **HTTP 406 envelope `{"statusCode":406,"message":"Transaction date not match.","data":null}`** for `transactionDate: "2026-06-10T00:00:00"` — although office 93's date is 10-Jun-2026 everywhere the server reports it (module token, register 1 export). Decoding the tokens shows why: the **login token** — the only one port 802 accepts — carries an **empty `TransactionDate` claim**; the module token carries `10-Jun-2026` but port 802 still refuses it (401 "signature key was not found", re-checked 06 Oct). The upload appears to compare the body's date with the token's claim, so **no collection can pass today**. Vendor blocker (see Blockers §1).

   The server binds with System.Text.Json, which reads **ISO 8601** — the shape it sends in the export (`2026-06-10T00:00:00`). The app now sends `2026-10-06T00:00:00`. The refusal happened during model binding, before any processing, so no record should have been written; worth confirming with the vendor. Note also: validation rejections arrive as `problem+json`, **not** the envelope, and System.Text.Json stops at the first unbindable field — so the amounts (sent as `1000.0` to fields the spec types `int`) are still untested.
2. **Duplicate protection.** An upload will eventually time out *after* the server has recorded it; a retry then posts the same cash twice. Whether the server deduplicates — and on what key — is unknown.
3. **`statuscode` values** beyond 200.

---

## 5. Not available

| Feature | Status |
| --- | --- |
| Member registration | No endpoint. No cascading location lookups (division / district / upazila / union) either. |
| Loan proposal submission | No endpoint. |
| Approval workflow (Checker → Approval → Disburse, Grace, Welfare) | No endpoints, and no action-level permission model — see §2. |
| Notifications / FCM registration | No endpoint. |
| Coordinates for map features | No usable data — see §3. |
| Register discovery for field officers | Endpoint exists but returns `null` for the Credit and Development Officer role — see §3. |
| Test environment | Not provided. All verification to date has run against live production. |

Full detail and what is needed for each: [COAST_MFI_API_Blockers.md](COAST_MFI_API_Blockers.md).

---

## 6. Integration checklist

For anyone writing a new client against this API:

1. **Two HTTP clients**, one per port. Do not switch base URLs.
2. **Read success from the envelope's `statusCode`**, not the HTTP status — and fall back to ProblemDetails when there is no envelope.
3. **Decode every number leniently.** Strings appear where numbers are expected, in login *and* in the export.
4. **Treat `role_id` as a list.**
5. **Never iterate register ids** — they are non-contiguous and names do not encode them. Use the list endpoint, but **do not assume it returns anything**: it yields `null` for field officers (§3), so a client needs a fallback path for registers it cannot discover.
6. **Never let an empty export overwrite local data.**
7. **Handle a negative `due`** as a credit.
8. **Re-authenticate before 3h20m**, using stored credentials.
9. **Keep the upload contract behind one adapter** until a successful POST has actually been observed.
10. **Expect two error shapes.** The envelope carries application errors; ASP.NET ProblemDetails carries framework validation. Handling only the first loses the message on the second.

---

**The complete export** is checked in at `coast_mfi/test/fixtures/export_register_1.json`, and the register-list and login responses beside it. The test suite parses all three on every run, so a change to any of these shapes fails a test rather than the app in the field.

---

*Companion documents: [COAST_MFI_API.postman_collection.json](../COAST_MFI_API.postman_collection.json) for runnable requests with per-request verification notes, and [COAST_MFI_API_Blockers.md](COAST_MFI_API_Blockers.md) for outstanding vendor requirements.*
