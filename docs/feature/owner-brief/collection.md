# Collection — owner brief

*COAST MFI field app · updated 05 Oct 2026*

This page explains, in plain terms, how a field officer records money with the app and the rules the app enforces. It describes what is built today. For the technical version, see [../collection_sheet.md](../collection_sheet.md).

---

## In one paragraph

An officer visits a group, opens its member list and taps each member in turn. For each member they enter what was taken (savings, loan instalment, DPS) and what was handed back (savings refund). The app shows **Cash In** and **Cash Out** as they type and stops them saving anything that breaks a rule. Saving happens **on the phone instantly, with or without internet**. The saved collections wait in a queue and are sent to COAST's system when there is a connection.

---

## How an officer moves through it

1. **Collection tab → register.** The officer's registers, as downloaded in the Sync tab. If there is only one, the app skips this step.
2. **Group list.** Each group with its progress (how many members are collected), so the officer can see which group is next.
3. **Member list.** Every member of the group in register-book order, with name, member code, and either:
   - **Due** — what the member owes on their loans today, or
   - **✓ and the amount** — already collected today.

   The list is read-only. Nothing is entered here.
4. **Member form.** Tapping a member opens their form (below). **Save** records it and returns to the list.

A bar at the bottom of the member list keeps a running total for the group: members collected so far, Cash In, Cash Out, and the money that should be in the bag (Cash In − Cash Out).

---

## The member form

At the top: the member's name and code, then two boxes that update as the officer types:

- **Cash In** — everything taken from the member on this visit.
- **Cash Out** — everything handed back to the member.

Below that, one line per section. Each line shows the figures on the left and the boxes to fill on the right.

### Compulsory saving and Voluntary saving

| Shown | Box | Starts as |
|---|---|---|
| **Balance** — what the member has saved | **Coll.** — amount deposited today | blank |
| | **Refund** — amount paid back to the member | blank |

- The officer may deposit **any amount**.
- **Refund rules:**
  1. A refund can't be more than that saving's balance. (You can't pay out money that isn't there.)
  2. **Compulsory refund + Voluntary refund together can't be more than 1,000.**
     - 500 + 500 = 1,000 → allowed
     - 500 + 600 = 1,100 → **not allowed**; the officer has to reduce one (e.g. 400 + 600)
- If either rule is broken, **Save is blocked** and a red message explains why. The app never quietly changes the amount the officer typed.

> **Why savings start blank:** the figure COAST's system sends for savings is the member's **balance** (often thousands), not a weekly amount. Pre-filling it would invite the officer to "collect" the whole balance.

### Loan (one line per loan)

| Shown | Box | Starts as |
|---|---|---|
| **Due** — the loan's outstanding amount | **Coll.** — instalment taken today | the loan's **Target**, or blank if it has none |
| **Target** — the expected instalment (or "—" if none) | **Rebate** tick box | unticked |

- The officer may enter **any amount**.
- **Rebate:** ticking *Rebate* replaces the Coll. box with a **Rebate amt** box, pre-filled with the loan's **Realizable Amount** (the amount that settles it early). It's blank if the system gives no such figure. Unticking brings the Coll. box back with its value. A loan is either collected or rebated on a visit, never both.
- A loan the member has **overpaid** (negative due) shows a small grey note with the credit amount and has no boxes. There is nothing to collect.

> **Today's data:** COAST's system sends a Target for only about **1 loan in 20**, so most loan boxes open blank and the officer types the amount. As the Target figures are filled in on the server, more boxes will be pre-filled automatically.

### DPS (one line per DPS account)

| Shown | Box | Starts as |
|---|---|---|
| **Balance** and **Target** | **Coll.** — amount deposited today | the DPS **Target** |

- **Any amount** is allowed, including less than the target.
- FDR accounts are **not** collected on this screen.

### Why a member may have no Loan or DPS line

The app shows exactly what COAST's system sends for that member. It hides nothing on its own.

- **No loan line:** the member has no loans (about 1 in 7 members in a typical register are savings-only).
- **No DPS line:** the system sent no DPS for that member. **At present COAST's system sends no DPS data for any member**, so DPS lines only appear in demo mode (see *Testing* below).

---

## How the totals are worked out

```
Cash In  = Compulsory Coll. + Voluntary Coll.
         + for each loan: its Coll. (or its Rebate, if Rebate is ticked)
         + each DPS Coll.

Cash Out = Compulsory Refund + Voluntary Refund
```

Example: Compulsory 200, Voluntary 50, loan 500, DPS 100, Compulsory refund 300
→ **Cash In 850**, **Cash Out 300**, money kept **550**.

**Save** is also disabled when nothing at all was entered (Cash In and Cash Out both zero). A visit where no money changed hands is not recorded.

---

## Saving, editing and sending

- **Saving never needs internet.** The record is written to the phone the moment the officer taps Save. Losing signal, or the app closing, cannot lose money already recorded.
- **One record per member per day.** Opening a member again on the same day shows what was saved, and saving again *replaces* it rather than adding a second record.
- **The date is the officer's working date** (shown at the top of the screen), not the phone's clock. An officer entering yesterday's collections the next morning sets the date first.
- **Sending:** saved collections queue up and are sent from the **Sync tab**, or automatically when a connection returns. The Sync tab shows how many are waiting and whether any failed.
- **Figures are frozen at save time.** If COAST's system later changes a member's due, a collection already saved is not altered.

---

## Changing or cancelling a collection before it is sent

On the **Sync** tab, tap a collection that is still *Waiting to upload* or that *Failed*:

- **Edit** opens the same member form, showing exactly what was entered — each loan, rebate, DPS and refund. Saving keeps the original date and the collection's place in the queue. A failed collection goes back to *Waiting to upload* and is tried again.
- **Delete** asks for confirmation, then removes it; the member shows as *not collected* again.
- A collection that is **being sent right now**, or that the server **already has**, cannot be changed — the screen says which.
- If the collection was already tried before, the app warns that it may have reached COAST's system, and suggests checking with a supervisor before changing it.

New-member entries can be edited and deleted the same way — editing opens the member form, and saving tries to register the member straight away. Loan proposals can be edited and deleted the same way; an edited proposal stays saved on the phone, since COAST's system has no way to receive proposals yet.

## Language and readability

- Works in **English and Bangla**. Amounts and dates stay in English digits in both languages, to match the paper register and COAST's web system.
- Lines rearrange themselves for **large text sizes** and small phones, so nothing is cut off.

---

## What depends on COAST's software vendor

These are outside the app and are being raised with the vendor:

| Item | Effect today |
|---|---|
| **Collection upload has never been confirmed.** The upload address exists, but there is no test server: the only server is the live one, so a test upload would create real records. | The app is built for it, but in testing, collections are "sent" to a stand-in on the phone, not to COAST's system. |
| **Data server (port 802) is down**: *"app failed to start"*. | Registers can't be downloaded right now. Sign-in still works. |
| **Credit and Development Officers get no registers** from the server. | The role this app is built for signs in but has nothing to collect against. A Branch Accountant at the same branch does get registers. |
| **Whole numbers or paisa?** The vendor's spec lists amounts as whole numbers, but loan dues have paisa (e.g. 6,694.87). | Uploads may be rejected or rounded until confirmed. |
| **Date format for uploads** is not specified. | The app sends month/day/year; this needs confirming. |
| **DPS vs FDR**: the spec gives no way to tell them apart. | The app treats an account as DPS unless it is marked FDR. |
| **Is a rebate cash?** The current design counts it in Cash In. | If COAST treats a rebate as a waiver, not cash, Cash In changes. This is a one-line change. |

---

## Testing without the server

**Demo mode** runs the whole app on the phone with built-in sample data. It never contacts COAST's server, so nothing can be written to the live system.

- The sample data is a real register from September 2026 with **made-up names and phone numbers**. It adds DPS accounts, loan targets and rebate amounts so every part of the form can be seen.
- **Sign in:**
  - any number and password, e.g. **4899 / 1234** — normal officer with registers
  - **7700** or **6613** — shows the "no registers" problem
  - password **wrong** — shows the wrong-password message
- **To see a DPS line:** open the **first member** of most groups, e.g. member 00284 in *Nil Dariya*.
- Airplane mode still behaves as "offline", so the queue-and-send-later behaviour can be tested.
- A **DEMO** ribbon appears in the corner of every screen.
