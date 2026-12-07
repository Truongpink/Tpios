

### TD-013 — Prefer the previously verified Lazada mission-list URL over HID coordinates

- Status: IMPLEMENTED / NOT RUNTIME VERIFIED
- Context: mission entry used HID at the center of `.lazcoins-check-in-date` even when a mission-list URL had already been captured from a page containing `.mission-item-center`. A runtime hit-test resolving to `WKChildScrollView` did not prove that the control received the tap.
- Decision: navigate to the persisted, sanitized mission-list URL first. If no valid distinct URL exists, use a unique visible DOM control click. Do not use a fixed-coordinate HID tap to open the mission list.
- Confirmation: continue observing the WebView and accept the transition only after visible `.mission-item-center` cards are detected.
- Consequence: the saved URL must have been captured from a verified mission-list page; live navigation still requires device testing.
