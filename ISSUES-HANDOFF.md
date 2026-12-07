

## 8. 2026-12-08 — CP-14: Mission entry navigation

- Source commit: `2e3ba6e460d6059a784f1a18d692c4be42c9f5d9`.
- Root cause VERIFIED from source + user log: mission-entry code preferred HID tap at the DOM element's center whenever the selector matched exactly once. The saved `missionsPageURL` fallback was reached only when the selector was absent/ambiguous. Runtime hit-test was `WKChildScrollView`, not proof of a button activation.
- Change: load the previously observed and persisted mission-list URL first; if no valid distinct URL exists, invoke the unique visible `.lazcoins-check-in-date` control through DOM click. Removed fixed-coordinate HID from mission-list entry only.
- Confirmation remains observer-driven: the list is accepted only after visible `.mission-item-center` is detected.
- Retry remains bounded to three attempts with a 20-second observation interval.
- NOT TESTED: build, workflow, app installation, live Lazada navigation. User must run the build workflow and verify on device.
- Separate issue: `#lazcoins-check-in-button` was not uniquely found in the supplied runtime log; this commit intentionally leaves check-in behavior unchanged.
