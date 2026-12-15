# TASK-XXX Report — <task name>

<!--
TASK_OUT template v1.1 — written by Claude Code at the end of the session.
File path: docs/out/TASK-XXX-<name>.md — same file name as the task in docs/in/.
If the task is re-run after a revision, add "## Run 2 — task v1.1 (date)" at the top; keep earlier runs below.
Be factual. Never claim a manual check or a test run that did not happen.
Riadul pastes this report (or its key sections) into the chat advisor for review.
-->

| Item | Detail |
|---|---|
| Task file | docs/in/TASK-XXX-<name>.md |
| Task version implemented | 1.0 |
| Date | DD Mon YYYY |
| Branch | task/TASK-XXX-<name> |
| Commits | <short hashes> |
| Merged into `develop` | yes — merge commit <hash>, branch deleted / no — <reason: review required, condition failed, blocked> |
| Outcome | **Done** / **Partial** / **Blocked** |

---

## 1. Summary
<!-- 3–6 lines: what now works, from the user's or system's point of view. -->

## 2. Files changed
| Action | Path | Note |
|---|---|---|
| created | | |
| modified | | |

## 3. Database
- Migration: `<revision id> <name>` / None
- Upgrade on fresh DB: pass/fail · Downgrade: pass/fail
- Config keys seeded:

## 4. API changes
| Method & path | Change | docs/api file updated |
|---|---|---|
| | | yes/no |

New error codes:

## 5. Tests
| Run | Command | Result |
|---|---|---|
| This task | `uv run pytest --task TASK-XXX` | N passed, N failed, N skipped |
| Regression (touched tasks) | `uv run pytest --task TASK-YYY` | |
| Flutter | `flutter test --plain-name "[TASK-XXX]"` | |
| Lint/type | `ruff`, `mypy`, `flutter analyze` | |
| Brand check | `check_brand_vocabulary.py` | |
| Full suite | not run (not approved) / run with approval: result | |

Test ids implemented vs task §12:
| Test id | Status | Note |
|---|---|---|
| TASK-XXX-T01 | pass | |

Coverage (orders/payments/refunds/ledger modules, if touched): xx%

Extra tests added beyond the task (and why):

## 6. Manual checks
| ID | Done by | Result / steps for Riadul |
|---|---|---|
| TASK-XXX-M01 | Riadul (pending) | <exact steps> |

## 7. Deviations from the task
<!-- Anything implemented differently from the task, with the reason. "None" if none. -->

## 8. Spec problems found
<!-- One block per problem. These come back to the chat advisor. -->
### SP-1: <title>
- **Where:** task §… / SRS FR-… / docs/api/<file>.md / docs/architecture/<file>.md
- **Problem:**
- **Options:** A) … B) …
- **Recommendation:**
- **Affects:** tasks TASK-…, docs …, SRS change needed: yes/no

## 9. Dependencies added
| Package | Version | Why | Approved in task / list |
|---|---|---|---|

## 10. Strings needing BN review
| Key | English | Bangla (draft) |
|---|---|---|

## 11. Follow-ups / tech debt
<!-- Ideas and shortcuts noted but NOT done in this task. -->
-

## 12. Docs updated
- [ ] docs/api/ (area file + README catalog)
- [ ] docs/architecture/ (which files: …)
- [ ] docs/PROGRESS.md
- [ ] docs/HANDOVER.md
- [ ] CLAUDE.md §15 commands (only if changed)

## 13. Suggested next step
<!-- One or two lines: what the next task should start from, plus anything Riadul must decide first. -->
