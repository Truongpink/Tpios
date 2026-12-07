# TPIOS — Project Charter

Last reviewed: 2026-12-07  
Repository: `Truongpink/Tpios`  
Working branch: `main`  
Governance: ECC Shin Universal 1.0.0

## 1. Project purpose

TPIOS is an iOS dynamic library (dylib) intended for an authorized injected/tweak environment. The repository contains Swift and Objective-C code for an in-app floating tool interface and supporting interaction, diagnostics, automation, and utility modules.

This repository is not documented as a standalone iOS application or an IPA project. The documented build output is an arm64 dylib named `TPIOS.dylib`, packaged as a versioned `tpiosNN.dylib` artifact.

## 2. Platform and build context

The repository README documents the following build environment:

- Architecture: arm64.
- Deployment target: iOS 15.0.
- Build runner: macOS with Xcode 26.6.
- Build approach: compile Objective-C sources to object files, then link Swift sources and objects with `swiftc`.
- CI entry points documented in the README: `.github/workflows/build.yml` and `.github/workflows/backup-release.yml`.

The README states that both workflows use `workflow_dispatch`. This is documentation of the reviewed repository snapshot, not a guarantee that workflow configuration has not changed since its last inspection. Re-check the workflow files before any future CI-related action.

## 3. Feature areas documented in the repository

The README describes a floating menu with these feature areas:

| Feature | Main source files documented |
|---|---|
| Location / location spoofing | `TPIOSLocation.swift`, `TPIOSLocationSpoofHook.swift` |
| Shopee Sale scanning | `TPIOSSale.swift`, `TPIOSSaleScanner.swift`, `TPIOSSaleData.swift` |
| Logs and network logs | `TPIOSLog.swift`, `TPIOSNetworkLog.swift` |
| Ad-blocking support | `TPIOSAdBlock.swift`, `TPIOSModelFilter.m` |
| Clock / server time | `TPIOSSaleClock.swift`, `TPIOSServerTime.swift` |
| Reload helpers | `TPIOSReload.swift` |
| StoreKit / IAP diagnostics | `TPIOSMenu.swift`, `TPIOSAppScanner.swift`, `TPIOSPaymentScanner.swift` |
| Multi-point touch automation | `TPIOSAutoClickPanel.swift`, `TPIOSTapTest.swift`, `CHMTouchBackend.m`, `CHMTouchBackend.h` |
| Lazada coin panel / automation area | `TPIOSCaoXu.swift` |

A file being present or named in documentation does not prove that every related feature is currently working at runtime.

## 4. Scope boundaries

- Preserve existing behavior unless the user explicitly requests a behavior change.
- Make the smallest change that addresses the approved task.
- Do not rewrite unrelated modules.
- Do not infer runtime success from source presence or a successful GitHub write.
- Keep project-specific knowledge and changes isolated to this repository.
- Do not copy secrets, API keys, credentials, private tokens, or personal data into project documentation.

## 5. Repository operating rules

1. Work on `main` only; do not create branches.
2. Fetch the latest `main` source and inspect relevant files before editing.
3. Do not run GitHub Actions, Codemagic, builds, deployment, release, device installation, or OTA unless the user explicitly authorizes the exact action.
4. Do not add automatic workflow triggers without explicit approval.
5. Do not delete or overwrite historical checkpoints.
6. Keep code changes and documentation changes within the approved scope.
7. Report evidence, untested items, risks, and next steps honestly.

## 6. Evidence and status vocabulary

Use these labels consistently:

- **VERIFIED** — directly checked against current source, tool output, or reproducible test evidence.
- **USER-REPORTED** — explicitly reported by the user; not independently reproduced.
- **ASSUMED** — a working hypothesis that still needs evidence.
- **BLOCKED** — cannot proceed because a required permission, dependency, or input is unavailable.
- **NOT TESTED** — no relevant test has been run.
- **RESEARCHED** — relevant sources have been inspected.
- **IMPLEMENTED** — a change exists in source.
- **VERIFIED** (work status) — the implemented behavior has passed the relevant verification. Do not use this merely because code was committed.

Feasibility classifications:

- A — VERIFIED FEASIBLE
- B — CONDITIONAL
- C — INSUFFICIENT DATA
- D — BLOCKED
- E — NOT RECOMMENDED

## 7. Source of truth and maintenance

- Current source on `main` is authoritative for implementation details.
- `README.md` is the repository's general technical overview.
- `CAOXU_PLAN.md` is a feature-specific checkpoint/history document for the Lazada coin workstream. Its dated checkpoint must not be silently treated as current runtime status.
- These ECC governance documents describe process and evidence; they do not replace source code, test logs, or user confirmation.
- Update this charter when platform, output, repository scope, or project-level constraints materially change.
