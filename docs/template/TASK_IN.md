# TASK-XXX-kebab-case-name

<!--
TASK_IN template v1.2 — written by the chat advisor, executed by Claude Code.
Rules:
- One task = one Claude Code session, about 5–10 files.
- Every section is required. Write "None" instead of deleting a section.
- File path: docs/in/TASK-XXX-kebab-case-name.md (the report uses the same name in docs/out/)
- When the task changes after Claude Code reports a spec problem, bump Version and add a change-log row.
-->

| Item | Detail |
|---|---|
| Version | 1.0 |
| Date | DD Mon YYYY |
| Slice | S? — <slice name> (see PROGRESS §2) |
| Depends on (must be merged) | TASK-XXX, TASK-XXX / None |
| Blocked by | OQ-XX, D-XX, SPEC-XX / None |
| Full suite | Recommended: yes/no — <reason>. Approved: no |
| Merge into develop | auto / after Riadul review (review when auth, payments, refunds, payouts, order/stock logic, or existing tables change — CLAUDE.md §12) |

---

## 1. Goal
<!-- 1–3 sentences. The user-visible or system-visible outcome when this task is merged. -->

## 2. Context — read before starting
<!-- Exact doc sections. Keep it short. -->
- SRS: §x.y
- PRODUCT: §x
- Architecture: docs/architecture/<file>.md → <section>
- API: docs/api/<file>.md → <section>
- Earlier reports: docs/out/TASK-XXX-name.md

## 3. Requirements covered
| ID | Requirement (short) | Covered fully / partly |
|---|---|---|
| FR-XXX-00 | | |
| NFR-X-00 | | |

## 4. In scope
-

## 5. Out of scope (do not build)
-

## 6. Files
<!-- Expected files. Claude Code stops and asks if the real list is much larger. -->
| Action | Path | Purpose |
|---|---|---|
| create | | |
| modify | | |

## 7. Data model and migration
<!-- Tables/columns/indexes/constraints. "None" if no DB change. One migration max unless stated. -->
- Migration name: `<short_name>`
- Changes:
- Seeded config keys:

## 8. API changes
<!-- For each endpoint: method + path, role, request, response, errors. Update the matching docs/api/<area>.md and the catalog in docs/api/README.md in this task. -->
| Method & path | Role | Request | Response | Errors |
|---|---|---|---|---|
| | | | | |

## 9. Business rules and config
| Rule | Value / source | Config key |
|---|---|---|
| | | |

## 10. UI and copy
<!-- Screens, states (loading/empty/error/success), and every new string with key + EN + BN. Brand rules: PRODUCT §2 and §7. Mark unreviewed Bangla as [BN-REVIEW]. -->
| Key | English | বাংলা |
|---|---|---|
| | | |

Screens / states:
-

## 11. Implementation notes and constraints
<!-- Constraints and pitfalls, not code. E.g. "use the atomic UPDATE from architecture/domain.md → Orders and stock", "use clock.now()". -->
-

## 12. Tests
<!-- Every test tagged with this task id: Python @pytest.mark.task("TASK-XXX"); Flutter description prefix "[TASK-XXX]". -->
| ID | Type (unit / integration / concurrency / widget) | Setup / input | Expected result |
|---|---|---|---|
| TASK-XXX-T01 | | | |
| TASK-XXX-T02 | | | |

Run:
```bash
cd backend && uv run pytest --task TASK-XXX
cd mobile && flutter test --plain-name "[TASK-XXX]"
```

## 13. Manual checks (for Riadul)
| ID | Steps | Expected |
|---|---|---|
| TASK-XXX-M01 | | |

## 14. Regression scope
- Earlier tasks whose files this task touches: TASK-XXX (files: …) → also run `--task TASK-XXX`
- Full suite recommended: yes/no — reason (yes when auth, payments, order/stock logic, or existing tables change)

## 15. Definition of done
- [ ] All tests in §12 pass; regression tests in §14 pass
- [ ] `ruff`, `mypy`, `flutter analyze` clean for changed files
- [ ] Brand vocabulary check passes
- [ ] No hard-coded user-facing strings; EN + BN added
- [ ] `docs/api/` and `docs/architecture/` files updated if affected
- [ ] `docs/PROGRESS.md` task row + `docs/HANDOVER.md` updated
- [ ] Report written: `docs/out/TASK-XXX-<name>.md`
- [ ] Committed on `task/TASK-XXX-<name>` with `TASK-XXX:` messages and pushed
- [ ] PR opened against `develop`; merged with `gh pr merge --merge --delete-branch` only if the header table says `auto` and all CLAUDE.md §12 conditions hold; otherwise opened as a draft PR for Riadul's review

## 16. Docs to update
- [ ] docs/api/<file>.md → …
- [ ] docs/architecture/<file>.md → …
- [ ] docs/PROGRESS.md
- [ ] docs/HANDOVER.md

## 17. Change log
| Version | Date | Change |
|---|---|---|
| 1.0 | DD Mon YYYY | Initial |
