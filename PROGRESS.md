# TPIOS — Project Progress Register

Last documentation review: 2026-12-07  
Repository: `Truongpink/Tpios` · Branch: `main`

## 1. How to read this register

This is a documentation baseline, not a live runtime dashboard.

- **RESEARCHED** — relevant source/documentation inspected.
- **IMPLEMENTED** — implementation exists in the source tree.
- **VERIFIED** — behavior passed the relevant test with evidence.
- **USER-REPORTED** — user reported the result; not independently reproduced.
- **NOT TESTED** — no current test evidence is available.

A source file existing is sufficient to say IMPLEMENTED only for the presence of the implementation, not for successful behavior.

## 2. Repository baseline

- The current `main` tree was inspected on 2026-12-07.
- General project documentation: `README.md`.
- Lazada coin feature history: `CAOXU_PLAN.md`.
- ECC Shin Universal 1.0.0 materials are present under `ECC-SHIN-UNIVERSAL-COMPLETE/ECC-SHIN-UNIVERSAL-v1.0/`.
- This documentation-only integration does not include a build, workflow run, device install, or runtime test.

## 3. Feature inventory

| Feature area | Source/documentation evidence | Implementation status | Runtime verification |
|---|---|---|---|
| Bootstrap and floating overlay | `TPIOSBootstrap.m`, `TPIOSEntry.swift`, `TPIOSController.swift`, README | IMPLEMENTED (source present/documented) | NOT TESTED in this documentation task |
| Main menu and panel styling | `TPIOSMenu.swift`, `TPIOSPanelStyle.swift`, README | IMPLEMENTED (source present/documented) | NOT TESTED in this documentation task |
| Location | `TPIOSLocation.swift`, `TPIOSLocationSpoofHook.swift`, README | IMPLEMENTED (source present/documented) | NOT TESTED in this documentation task |
| Sale / product scanning | `TPIOSSale*.swift`, README | IMPLEMENTED (source present/documented) | NOT TESTED in this documentation task |
| Logs / network logs | `TPIOSLog.swift`, `TPIOSNetworkLog.swift`, README | IMPLEMENTED (source present/documented) | NOT TESTED in this documentation task |
| Ad-blocking support | `TPIOSAdBlock.swift`, `TPIOSModelFilter.m`, README | IMPLEMENTED (source present/documented) | NOT TESTED in this documentation task |
| Clock / server time | `TPIOSSaleClock.swift`, `TPIOSServerTime.swift`, README | IMPLEMENTED (source present/documented) | NOT TESTED in this documentation task |
| Reload helpers | `TPIOSReload.swift`, README | IMPLEMENTED (source present/documented) | NOT TESTED in this documentation task |
| StoreKit / IAP diagnostics | `TPIOSAppScanner.swift`, `TPIOSPaymentScanner.swift`, README | IMPLEMENTED (source present/documented) | NOT TESTED in this documentation task |
| Multi-point touch | `TPIOSAutoClickPanel.swift`, `TPIOSTapTest.swift`, `CHMTouchBackend.m/.h`, README | IMPLEMENTED (source present/documented) | NOT TESTED in this documentation task |
| Lazada coin automation | `TPIOSCaoXu.swift`, `CAOXU_PLAN.md` | IMPLEMENTED (source present; details need fresh source review) | Historical checkpoint only; current runtime NOT TESTED |

## 4. Lazada coin checkpoint — historical evidence, not current status

`CAOXU_PLAN.md` contains a checkpoint dated 2026-11-17. It records:

- User-reported successful manual recording of the Điểm danh and Nhận DOM targets.
- User-reported successful automatic claim tap.
- Several other steps marked as implemented but awaiting runtime confirmation.
- Scrolling the task list was recorded as incorrect, and task execution/return-to-list/complete-queue behavior was not confirmed.
- The checkpoint explicitly says the then-current source had not been build/runtime tested.

These are historical records from that document. They must be rechecked against newer commits and current user test results before being presented as the current state.

## 5. Build and verification

- Build configuration described in README: arm64, iOS 15.0 deployment target, macOS/Xcode 26.6, Swift + Objective-C linking.
- Build status for this documentation-only task: **NOT TESTED**.
- GitHub Actions status for this task: **NOT RUN**.
- Device installation/runtime status for this task: **NOT TESTED**.

## 6. Updating progress

After each meaningful code change or test, add/update the relevant row only when evidence supports it. Record:

1. Date and tested commit SHA.
2. Source files changed and their blob SHAs.
3. Build result, including workflow/run reference if the user authorized it.
4. Exact test action and observed result.
5. Regression checks performed.
6. Remaining risks and next checkpoint.

Never infer build success from a successful source commit. Never infer runtime success from build success alone.
