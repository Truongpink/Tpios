# TPIOS — Issues and Session Handoff

Last reviewed: 2026-12-07  
Repository: `Truongpink/Tpios` · Branch: `main`

## 1. Handoff rules

A future session must:

1. Fetch the latest `main` commit before acting.
2. Read `PROJECT.md`, `ARCHITECTURE.md`, `TECHNICAL-DECISIONS.md`, `PROGRESS.md`, and this file.
3. Read `README.md` for the current repository overview.
4. For Lazada coin work, read `CAOXU_PLAN.md` and inspect the current `TPIOSCaoXu.swift`; do not rely on old conversational code or stale blob SHAs.
5. Separate user reports, source observations, hypotheses, and test results.
6. Confirm the exact scope before changing files or performing external actions.
7. Preserve previous checkpoints and update this handoff after material findings.

## 2. Known issue / investigation ledger

### ISSUE-001 — Lazada task-list scrolling and end-to-end task flow

- Evidence source: `CAOXU_PLAN.md`, checkpoint dated 2026-11-17.
- Evidence status: **USER-REPORTED / HISTORICAL** for the scrolling symptom; the checkpoint records that scrolling moved to the Điểm danh page instead of correctly processing the task list.
- Historical status in that checkpoint:
  - The manual Điểm danh and Nhận DOM targets had been recorded.
  - The user had reported that the automatic Nhận xu tap worked.
  - Correct task-list scrolling was marked unresolved.
  - Opening and executing tasks, returning to the task list, sequential processing, and end-of-list completion were not confirmed.
- Current status: **NOT REVALIDATED** against the latest source/runtime as of this documentation update.
- Root cause: **NOT CONFIRMED** in the inspected checkpoint.
- Safe next step:
  1. Fetch the latest `TPIOSCaoXu.swift` and inspect the current scroll/task navigation implementation.
  2. Compare current code with the historical checkpoint without assuming it is unchanged.
  3. Obtain fresh runtime logs or user observations for the current build.
  4. Identify the actual task-list scroll container using DOM evidence before changing scroll logic.
  5. Protect the previously user-reported working claim path and perform regression checks after any approved change.
- Do not mark resolved until the current build is tested on the target app and the task list can be traversed without unintended navigation.

## 3. No other active defects asserted

This handoff does not declare other features defect-free. The current task was a documentation-only integration and did not perform a full source audit, build, or runtime test. Add issues only when supported by evidence.

## 4. Session handoff template

Append a new entry for each substantial session:

### YYYY-MM-DD — <short task title>

- Starting commit:
- Ending commit:
- Scope approved:
- Files changed:
- Evidence inspected:
- Actions performed:
- Build / workflow result:
- Runtime test and observed result:
- Status changes (RESEARCHED / IMPLEMENTED / VERIFIED):
- Regressions checked:
- Untested items / risks:
- Next step:

## 5. Escalation and stop conditions

Stop and report before proceeding if:

- The current branch is not `main`.
- The latest source differs materially from the checkpoint being relied upon.
- A requested action would exceed the user's approved scope.
- A change risks breaking behavior previously confirmed by the user.
- Required logs, source, permissions, or test environment are unavailable.
- A workflow/build/release/device operation has not been explicitly authorized.

Do not invent a root cause or claim a fix when evidence is insufficient.
