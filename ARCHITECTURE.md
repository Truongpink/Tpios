# TPIOS — Architecture Notes

Last reviewed: 2026-12-07  
Repository: `Truongpink/Tpios` · Branch: `main`

## 1. Architecture overview

TPIOS is documented as an injected iOS dynamic library. The implementation is primarily Swift with Objective-C support for selected low-level hooks and touch dispatch.

The architecture below records relationships described in the repository README and corroborated by the named source files. It is a source-oriented map, not a claim that every path has been runtime-tested.

## 2. Startup and overlay flow

The README documents this startup sequence:

1. `TPIOSBootstrap.m` uses a dylib constructor to schedule initialization on the main queue.
2. `TPIOSGADPresentationBlocker.m` installs Google Mobile Ads presentation-blocking hooks.
3. `TPIOSWebDiagnostics.swift` installs WKWebView diagnostics.
4. `TPIOSEntry.swift` exports and invokes `TPIOSStart()`.
5. `TPIOSStart()` installs the cart-response collector `TPIOSCartBody`, then calls `TPIOSController.start()`.
6. `TPIOSController.swift` manages the floating pass-through window, floating button, and menu presentation.
7. `TPIOSStop()` is documented as the exported stop point for closing the overlay and clearing controller state.

### Overlay components

| Component | Responsibility documented in README |
|---|---|
| `FloatingButton.swift` | Draggable floating button |
| `TPIOSController.swift` | Overlay lifecycle, retry until a foreground scene is available, menu opening, dragging and opacity behavior |
| `TPIOSPassThroughWindow` (in controller implementation) | Retains touch handling for TPIOS UI and passes empty areas through to the underlying app |
| `TPIOSMenu.swift` | Main menu, draggable header, resize affordance and screen-bound constraints |
| `TPIOSPanelStyle.swift` | Shared panel styling and frame synchronization |

## 3. Feature modules

| Feature area | Main files documented |
|---|---|
| Location | `TPIOSLocation.swift`, `TPIOSLocationSpoofHook.swift` |
| Sale / Shopee scanning | `TPIOSSale.swift`, `TPIOSSaleScanner.swift`, `TPIOSSaleData.swift` |
| Logging | `TPIOSLog.swift`, `TPIOSNetworkLog.swift` |
| Ad-blocking | `TPIOSAdBlock.swift`, `TPIOSModelFilter.m`, `TPIOSGADPresentationBlocker.m` |
| Clock / server time | `TPIOSSaleClock.swift`, `TPIOSServerTime.swift` |
| Reload | `TPIOSReload.swift` |
| StoreKit / app diagnostics | `TPIOSAppScanner.swift`, `TPIOSPaymentScanner.swift`, `TPIOSMenu.swift` |
| Multi-point touch | `TPIOSAutoClickPanel.swift`, `TPIOSTapTest.swift`, `CHMTouchBackend.h`, `CHMTouchBackend.m` |
| Lazada coin feature | `TPIOSCaoXu.swift` |

## 4. Touch automation path

The README describes the touch feature as a Swift UI/scheduler with an Objective-C low-level backend:

1. `TPIOSMenu.swift` opens the touch feature.
2. `TPIOSTapTest.swift` finds the underlying foreground app window and creates the panel.
3. `TPIOSAutoClickPanel.swift` stores ordered points and timing settings, renders markers, and schedules sequential DOWN/UP cycles.
4. `CHMTouchBackend.h/.m` exposes the backend API and constructs/dispatches touch events.

The README documents a sequential, single-contact model: a point receives DOWN, then UP at the same active point, then the scheduler advances. This is not simultaneous multi-touch.

The README also describes use of private/dynamic iOS APIs and HID-related entry points. Compatibility and behavior can vary by iOS version and target application; do not assume universal support.

## 5. Build and packaging path

The README documents:

- Objective-C source compilation to object files.
- Swift compilation/linking with those objects using `swiftc`.
- arm64 dylib output with iOS 15.0 deployment target.
- macOS + Xcode 26.6 runner.
- Versioned artifact packaging.

Workflow names documented in README:

- `.github/workflows/build.yml`
- `.github/workflows/backup-release.yml`

Before any CI action, fetch the current workflow definitions and inspect triggers, permissions, secrets usage, release effects, and external pushes. This architecture note does not authorize running them.

## 6. Dependency and data-flow cautions

- Treat private iOS selectors, IOKit/HID symbols, BackBoardServices, UIKit event internals, and app-specific WebView DOM as compatibility-sensitive.
- Do not infer the complete dependency graph from filenames alone.
- Do not claim network payload collection, StoreKit inspection, ad blocking, or location spoofing is operational without feature-specific verification.
- Keep credentials and user data out of logs and documentation.
- When changing a module, inspect its callers, shared UI/controller state, and Objective-C/Swift boundary before editing.

## 7. Evidence gaps

The following are not established by this document alone:

- A complete compiler-level dependency graph.
- A full symbol/API inventory for every module.
- Runtime compatibility across all supported iOS versions or target apps.
- Current build success or installed-device behavior.
- Whether every feature listed in the README remains functional in the latest source.

Update this file only after inspecting the relevant current source. Mark inferred relationships explicitly and keep runtime evidence separate.
