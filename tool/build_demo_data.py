#!/usr/bin/env python3
"""Builds assets/demo/demo_data.json.gz — the data served in demo mode.

Run from the repo root after changing a fixture or this script:

    python3 tool/build_demo_data.py

Source: the real export captured on 07 Sep 2026 (test/fixtures/). Every figure,
id and quirk is kept — negative dues, null targets, missing generalSaving — so
the app is exercised against what the server really sends. Two things change:

1. **Identities are replaced.** Names, phone numbers and addresses are swapped
   for generated ones, so no real member's details ship inside the app.
2. **Extras the live data lacks are added**, deterministically, so every part
   of the collection form can be tested: DPS holdings (the live export has
   none), loan targets (null for 95%) and realizable amounts for rebate
   (null for 82%). One member also holds two DPS and an FDR.

A second register (id 7, "Reg-05" — ids are non-contiguous on the live server
too) is cut from register 1's first groups with every id offset, so switching
between registers can be tested. Registers 2, 3 and 4 have no export and come
back empty, exactly as the server answers an unknown register.
"""

import copy
import gzip
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FIXTURES = ROOT / "test" / "fixtures"
OUT = ROOT / "assets" / "demo" / "demo_data.json.gz"

FIRST = ["Ayesha", "Fatema", "Rokeya", "Nasrin", "Shirin", "Taslima", "Salma",
         "Morium", "Jahanara", "Rahima", "Kulsum", "Sufia", "Halima", "Rina",
         "Parvin", "Shahida", "Monowara", "Rehana", "Laily", "Asma"]
LAST = ["Begum", "Akter", "Khatun", "Bibi", "Sultana", "Parvin", "Nahar",
        "Jahan", "Islam", "Rahman"]
PLACES = ["Kolatoli", "Jhilongja", "Khurushkul", "Eidgah", "Chowfoldandi",
          "Islamabad", "Pokkhali", "Bharuakhali"]


def demo_name(member_id: int) -> str:
    return f"{FIRST[member_id % len(FIRST)]} {LAST[(member_id // 7) % len(LAST)]}"


def demo_phone(member_id: int) -> str:
    return f"017{member_id * 7919 % 100000000:08d}"


def demo_address(member_id: int) -> str:
    return f"House {member_id % 90 + 1}, {PLACES[member_id % len(PLACES)]}, Cox's Bazar"


def anonymise(member: dict) -> None:
    mid = member["memberId"]
    member["memberName"] = demo_name(mid)
    if member.get("contactNoOwn"):
        member["contactNoOwn"] = demo_phone(mid)
    if member.get("presentAddress"):
        member["presentAddress"] = demo_address(mid)


def add_extras(export: dict) -> None:
    seen_groups = set()
    loan_index = 0
    for member in export["members"]:
        # Loans: give some a target and some a realizable amount.
        for loan in member.get("loans", []):
            due = loan.get("due") or 0
            if due > 0:
                loan_index += 1
                if loan_index % 4 == 0:
                    loan["target"] = float(round(max(100, min(due, due * 0.1))))
                if loan_index % 3 == 0:
                    loan["realizableAmount"] = round(due * 0.95, 2)

        # DPS: the first member of every group holds one, in the vendor spec's
        # shape {summaryId, accountNo, Target, Amount}.
        gid = member["groupId"]
        if gid not in seen_groups and member.get("generalSaving"):
            seen_groups.add(gid)
            mid = member["memberId"]
            member["termSavings"] = [{
                "summaryId": 900000 + mid,
                "accountNo": f"DPS-{member['memberCode']}",
                "Target": 500,
                "Amount": 1000 + (mid * 37) % 9000,
            }]

    # One member with two DPS and an FDR (the FDR must not become a DPS line).
    for member in export["members"]:
        if member.get("termSavings"):
            mid = member["memberId"]
            member["termSavings"] += [
                {"summaryId": 950000 + mid, "accountNo": f"DPS2-{member['memberCode']}",
                 "Target": "250", "Amount": "4200.50"},
                {"summaryId": 980000 + mid, "accountNo": f"FDR-{member['memberCode']}",
                 "Target": 0, "Amount": 50000},
            ]
            break


def second_register(export: dict, groups_to_take: int = 3) -> dict:
    """Register 7: register 1's first groups, every id offset so nothing collides."""
    reg = copy.deepcopy(export)
    keep = {g["groupId"] for g in reg["groups"][:groups_to_take]}
    reg["groups"] = [g for g in reg["groups"] if g["groupId"] in keep]
    reg["members"] = [m for m in reg["members"] if m["groupId"] in keep]
    for g in reg["groups"]:
        g["groupId"] += 100000
        g["groupName"] = f"{g['groupName']} (R7)"
    for m in reg["members"]:
        m["memberId"] += 100000
        m["groupId"] += 100000
        m["memberCode"] = f"7{m['memberCode']}"
        gs = m.get("generalSaving")
        if gs:
            for k in ("compulsorySummaryId", "voluntarySummaryId"):
                if gs.get(k) is not None:
                    gs[k] += 1000000
        for loan in m.get("loans", []):
            loan["summaryId"] += 1000000
        for t in m.get("termSavings", []):
            t["summaryId"] += 1000000
        anonymise(m)
    return reg


def main() -> None:
    envelope = json.loads((FIXTURES / "export_register_1.json").read_text())
    export = envelope["data"]
    registers = json.loads((FIXTURES / "export_registers.json").read_text())["data"]["registers"]

    for m in export["members"]:
        anonymise(m)
    add_extras(export)

    data = {
        "_note": "Generated by tool/build_demo_data.py from the 07 Sep 2026 capture. "
                 "Identities are fake; figures are real. Demo mode only.",
        "registers": registers,
        "exports": {"1": export, "7": second_register(export)},
    }
    OUT.parent.mkdir(parents=True, exist_ok=True)
    raw = json.dumps(data, separators=(",", ":"), ensure_ascii=False).encode()
    OUT.write_bytes(gzip.compress(raw, mtime=0))

    r1, r7 = data["exports"]["1"], data["exports"]["7"]
    loans = [l for m in r1["members"] for l in m["loans"]]
    print(f"wrote {OUT.relative_to(ROOT)} ({OUT.stat().st_size // 1024} KB gz, {len(raw) // 1024} KB raw)")
    print(f"register 1: {len(r1['groups'])} groups, {len(r1['members'])} members, "
          f"{sum(1 for m in r1['members'] if m['termSavings'])} with termSavings, "
          f"{sum(1 for l in loans if l.get('target') is not None)} loans with target, "
          f"{sum(1 for l in loans if l.get('realizableAmount') is not None)} with realizableAmount")
    print(f"register 7: {len(r7['groups'])} groups, {len(r7['members'])} members")
    print("registers listed:", [(r["registerId"], r["registerName"]) for r in registers])


if __name__ == "__main__":
    main()
