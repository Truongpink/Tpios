# TPIOS — Technical Decision Record

Last reviewed: 2026-12-07  
Branch: `main`

This file records decisions supported by repository documentation or explicit project constraints. It does not convert assumptions into decisions. Add new entries rather than silently rewriting historical decisions.

## Decision log

### TD-001 — Deliver a dylib, not a standalone app

- Status: **DOCUMENTED**
- Evidence: `README.md` describes `TPIOS.dylib` as the output and explicitly distinguishes it from a standalone Xcode app or IPA.
- Decision: Treat the repository's documented product as an arm64 iOS dynamic library for an injected/tweak environment.
- Consequence: Build, packaging, and runtime validation must be appropriate to a dylib loaded into a target process.

### TD-002 — Keep the current Swift / Objective-C split

- Status: **DOCUMENTED**
- Evidence: README startup and touch-automation descriptions identify Swift UI/control modules and Objective-C bootstrap / low-level touch backend files.
- Decision: Preserve the current language boundary unless a specific, verified requirement justifies changing it.
- Consequence: Changes crossing the Swift/Objective-C boundary require checking exported symbols, headers, calling conventions, and linking behavior.

### TD-003 — Work on main only

- Status: **USER-CONSTRAINT**
- Evidence: Project operating instructions and `CAOXU_PLAN.md` state that `main` is the only permitted working branch.
- Decision: Do not create or switch to feature branches for routine project work.
- Consequence: Fetch the latest `main` and inspect the exact target files before editing. Keep each approved change narrowly scoped.

### TD-004 — No unapproved CI/build/release/device operations

- Status: **USER-CONSTRAINT**
- Evidence: `CAOXU_PLAN.md` explicitly prohibits running GitHub Actions/Codemagic/build without clear user permission; the project operating constraints also prohibit unapproved deployment/release/installation.
- Decision: Do not dispatch workflows, build, deploy, release, flash, install, or perform OTA unless the user explicitly authorizes the specific action.
- Consequence: A source commit is not a build or runtime verification. Report those states separately.

### TD-005 — Preserve verified behavior and use minimal changes

- Status: **USER-CONSTRAINT / PROJECT DOCUMENTATION**
- Evidence: `CAOXU_PLAN.md` requires preserving the working claim selector and avoiding unrelated changes; README describes shared overlay and touch infrastructure.
- Decision: Prefer the smallest change and protect behavior already confirmed by evidence.
- Consequence: Before editing, identify regression surfaces and define checks for previously working functions.

### TD-006 — Do not equate source presence with runtime success

- Status: **PROJECT DOCUMENTATION**
- Evidence: README explicitly says source presence does not mean all features have been tested on every app/iOS version. `CAOXU_PLAN.md` distinguishes implemented code from runtime-confirmed behavior.
- Decision: Track RESEARCHED, IMPLEMENTED, and VERIFIED independently.
- Consequence: Never promote a feature to VERIFIED solely because code exists or a commit succeeded.

### TD-007 — Maintain append-only feature checkpoints

- Status: **PROJECT DOCUMENTATION**
- Evidence: `CAOXU_PLAN.md` requires recording each test, commit/blob, result, regression, and next checkpoint while retaining historical entries.
- Decision: Keep feature history and append new checkpoints rather than deleting prior evidence.
- Consequence: Every meaningful feature test or change should update its feature-specific log.

## Change control

For a new technical decision, record:

1. Decision ID and date.
2. Status: PROPOSED, ACCEPTED, SUPERSEDED, or REJECTED.
3. Context and verified evidence.
4. Decision and alternatives considered.
5. Affected files/modules.
6. Consequences, risks, and verification plan.
7. Approval scope when the decision requires user authorization.

Do not add a decision as ACCEPTED merely because an implementation was suggested. A proposal remains PROPOSED until the user approves it or project evidence establishes it.

### TD-008 — Reset Lazada task completion state by local calendar day

- Status: IMPLEMENTED / NOT RUNTIME VERIFIED
- Context: task names and completion flags were persisted without a day boundary, so yesterday's completion state could carry into a new daily task cycle.
- Decision: persist a yyyy-MM-dd key using the device's current calendar/time zone; clear the previous daily task snapshot when the key changes.
- Affected file: TPIOSCaoXu.swift.
- Consequence: the next observed mission snapshot becomes the source of the new day's queue. Runtime rollover still needs device verification.

### TD-009 — Pause automation across iOS background interruption

- Status: IMPLEMENTED
- Context: WebView timers and HID automation cannot be relied on while iOS suspends or terminates the host process; resuming an interrupted action automatically could repeat a task.
- Decision: restart passive observation when the app returns to foreground, but leave automation paused until the user explicitly starts it again.
- Affected file: TPIOSCaoXu.swift.
- Consequence: this is not unattended background automation. No claim is made that tasks continue while the app is backgrounded or terminated.

### TD-010 — Require positive evidence before marking a task complete

- Status: IMPLEMENTED / NOT RUNTIME VERIFIED
- Context: absence of a visible claim button alone is ambiguous and can occur before a task is completed.
- Decision: only mark the task complete when the task card contains an explicit completion/claimed marker; otherwise retain an unverified state and do not promote it to completed.
- Affected file: TPIOSCaoXu.swift.
- Consequence: some Lazada task cards may use different status labels. Add verified labels only after observing real DOM; do not weaken this check based on assumptions.


### TD-011 — Keep the user-facing Lazada log task-focused

- Status: IMPLEMENTED / NOT RUNTIME VERIFIED
- Context: observer diagnostics, DOM/native dumps, URL tracking, screen changes and scroll progress obscured actual task outcomes.
- Decision: keep the main log focused on task synchronization, actions, outcomes and actionable errors; retain internal state for automation without logging every observer cycle or scroll movement.
- Consequence: detailed DOM diagnostics must be requested or emitted only for a specific actionable failure, not mixed into the normal log.

### TD-012 — Preserve valid mission-card titles independently of known task keywords

- Status: IMPLEMENTED / NOT RUNTIME VERIFIED
- Context: the previous sync path filtered authoritative `.mission-item-center` card titles through a keyword-based task-name classifier, which could omit valid task types.
- Decision: accept normalized card titles within a bounded length and exclude only known UI labels/metadata; classify execution support separately from discovery.
- Consequence: newly discovered task types remain visible in the queue but must not be clicked until a safe handler and completion criterion exist.


### TD-013 — Prefer the previously verified Lazada mission-list URL over HID coordinates

- Status: IMPLEMENTED / NOT RUNTIME VERIFIED
- Context: mission entry used HID at the center of `.lazcoins-check-in-date` even when a mission-list URL had already been captured from a page containing `.mission-item-center`. A runtime hit-test resolving to `WKChildScrollView` did not prove that the control received the tap.
- Decision: navigate to the persisted, sanitized mission-list URL first. If no valid distinct URL exists, use a unique visible DOM control click. Do not use a fixed-coordinate HID tap to open the mission list.
- Confirmation: continue observing the WebView and accept the transition only after visible `.mission-item-center` cards are detected.
- Consequence: the saved URL must have been captured from a verified mission-list page; live navigation still requires device testing.

### TD-014 — Chỉ kích hoạt control Kiếm thêm đã nhận diện theo nhãn và semantics

- Status: IMPLEMENTED / NOT RUNTIME VERIFIED
- Context: source dùng `.lazcoins-check-in-date` làm điểm click; fallback có thể gọi click trên một div không có semantics tương tác. Log runtime ghi nhận click DOM (div) nhưng danh sách không mở.
- Evidence: source history commit `0c45a6814f0e5553239a4502f703f2b2678884d6` cho thấy nhận diện trước đó dựa trên nhãn “Kiếm thêm” / “Kiếm thêm xu”; source hiện tại và log người dùng cho thấy nhánh date-card/div không xác nhận được điều hướng.
- Decision: tìm nhãn Kiếm thêm chính xác, chọn ancestor có semantics tương tác; ưu tiên href Lazada hợp lệ nếu tồn tại. Không click div chung. Chỉ xác nhận khi `.mission-item-center` xuất hiện.
- URL list đã xác nhận được lưu thêm ở dạng đầy đủ, giữ query string và bỏ fragment; giữ trường path cũ để tương thích dữ liệu đã lưu.
- Affected file: `TPIOSCaoXu.swift`.
- Consequence: nếu DOM hiện tại không cung cấp nhãn/ancestor tương tác hoặc href, hệ thống sẽ không click mù; cần runtime DOM evidence để bổ sung selector chính xác.

### TD-015 — Chống route Kiếm thêm cũ và bỏ qua nhiệm vụ không có handler

- Status: IMPLEMENTED / NOT RUNTIME VERIFIED
- Context: video ngày 2026-12-15 ghi nhận URL danh sách được thử nhưng UI vẫn ở trang Xu/Điểm danh; fallback log control DOM dạng `div`, sau đó không thấy `.mission-item-center`. Source giữ URL nhiệm vụ qua ngày và dùng synthetic `target.click()` trong fallback.
- Decision:
  1. Xóa URL nhiệm vụ đã lưu khi ngày nhiệm vụ thay đổi.
  2. Chỉ thử URL lưu một lần trong mỗi lần mở trang Điểm danh; nếu không xác nhận được danh sách, chuyển sang control hiện tại.
  3. Với control không có href, xác định điểm chạm bên trong target bằng `elementFromPoint`, gửi HID DOWN/UP qua đúng WebView window; chỉ observer thấy `.mission-item-center` mới được tính là mở danh sách.
  4. Sau khi quét claim độc lập, nhiệm vụ không thuộc handler `scroll` hiện có được skip ngay. Lặp `scrollIntoView` tối đa 3 lần rồi skip, không đánh dấu completed.
- Affected file: `TPIOSCaoXu.swift`.
- Protected behavior: `tapCheckInIfNeeded`, selector/flow claim `.mission-item-btn-claim`, hộp thoại OK không đổi.
- Consequence: nếu control hiện tại không có điểm DOM hợp lệ, WebView/HID không cùng cửa sổ hoặc overlay chặn touch, automation sẽ không giả báo thành công; cần runtime evidence để xử lý tiếp.
- Verification: source diff reviewed; compile/build/device runtime NOT TESTED.


### TD-016 — Cho phép state machine chạy pha cuộn trên URL trang chi tiết

- Status: IMPLEMENTED / NOT RUNTIME VERIFIED
- Context: video 170,8 giây cho thấy automation mở được trang gian hàng PUMA nhưng vẫn ở trang đó đến cuối video; reward row có nút “Nhận” và 600 xu.
- VERIFIED source cause: URL guard trong `driveAutomation(in:)` cho phép `.waitingForPage` và `.returning`, nhưng loại `.scrolling`. Trang chi tiết có URL khác `missionsPageURL`, khiến hàm return trước switch và state machine không thể hết thời lượng cuộn hoặc bắt đầu quay lại.
- Decision: cho phép `.scrolling` đi qua guard khi đang xử lý trang chi tiết. Giữ nguyên guard cho các phase khác.
- Affected file: `TPIOSCaoXu.swift`.
- Protected: điểm danh, claim trên thẻ danh sách, OK dialog, phân loại task và workflow.
- Consequence: pha cuộn trang chi tiết có thể chạy theo thời lượng hiện tại và chuyển sang luồng quay lại danh sách. Việc nút Nhận 600 xu trên trang chi tiết có được claim hay không vẫn chưa xác định; không click mù khi chưa có DOM.
- Verification: source edit committed; compile/build/device runtime NOT TESTED.

### TD-017 — Chỉ đóng Exclusive Voucher khi xác định duy nhất nút X

- Status: IMPLEMENTED / NOT RUNTIME VERIFIED
- Context: user screenshot shows an “Exclusive Voucher” modal blocking the mission screen; its DOM and exact close selector are not visible in the screenshot.
- Decision: detect the visible heading in the Lazada WebView, search its popup container for explicit X/close/dismiss controls, and send HID only when exactly one candidate is identified. Hold other automation while the popup remains. Require a later observer pass to see the popup disappear; do not treat touch dispatch as success.
- If the candidate is missing or ambiguous, do not tap. Record a concise diagnostic.
- Affected file: `TPIOSCaoXu.swift`.
- Verification: source reviewed; actual popup DOM and HID hit-test NOT TESTED.

### TD-018 — Mở rộng timed visit có giới hạn cho product/video

- Status: IMPLEMENTED / NOT RUNTIME VERIFIED
- Context: current `missionKind` identifies scroll, product, video, search, game, notification and other; both execution paths previously allowed only scroll (plus claim), explaining why other task kinds were skipped.
- Decision: reuse the existing timed visit/scroll/return state machine for `product` and `video` tasks as well as `scroll`. Preserve duration parsing and existing positive completion rules; do not mark a task complete merely because the task page was opened or scrolled.
- Search/game/notification/other remain unsupported until their exact task action and Lazada completion criteria are observed. No blind search submission, game interaction, or notification permission change.
- Affected file: `TPIOSCaoXu.swift`.
- Verification: source diff reviewed; build and runtime NOT TESTED.
### TD-019 — Watchdog phục hồi nhiệm vụ bị chặn

- Status: IMPLEMENTED / NOT RUNTIME VERIFIED
- Context: popup without a unique close control and navigation/scroll branches could return indefinitely without advancing the automation state.
- Decision: share a bounded recovery path. If the popup is ambiguous/missing close, never tap blindly; skip the current task if already on mission list, otherwise enter returning. For WebView task-page wait, timeout after 25 seconds. Return via WebView history first, then validated mission-list URL. If not confirmed, retry saved URL once after 12 seconds and release the task after 25 seconds.
- Native path: missing scroll container is bounded to 25 seconds; invalid scroll container enters return. Missing WebView/route releases the task rather than retaining a permanent lock.
- Task timeout means attempted/skipped, not completed. Claim and OK verification remain separate.
- Affected file: TPIOSCaoXu.swift.
- Verification: source edits and repository diff inspected; build/runtime NOT TESTED.
- Follow-up: source commit 47254bb0fc65867c31616d99fc095b024fcdbc4c handles popup detection even when no task index is active. On the mission-list URL it reloads once; outside the list it navigates Back or the validated list URL without requiring an active task.
- Follow-up source commit e49d46fa07ac47923db8259627fa0e16f2e6c9ea: when WebView has no Back history, wait 25 seconds before loading the previously validated mission-list URL.

### TD-020 — Use declared timed-visit capability at task selection

- Status: IMPLEMENTED / NOT RUNTIME VERIFIED
- Evidence: WebView `.selecting` hard-coded `kind == "scroll"`, contradicting `supportsTimedVisitHandler` which returns true for `scroll`, `product`, `video`.
- Decision: replace hard-coded gate with `supportsTimedVisitHandler(for:)` so supported product/video tasks can enter the existing timed-visit state machine.
- Limitation: this shared visit/scroll handler does not establish completion of task-specific requirements (e.g. view two deals). Search/game/notification/other require page-specific verified flows and remain unsupported.
- Affected file: `TPIOSCaoXu.swift`. Build/runtime NOT TESTED.


### TD-021 — Separate live automation progress from diagnostic log

- Status: IMPLEMENTED / NOT RUNTIME VERIFIED.
- Decision: route every appendLog message to a compact latest-step progress label positioned immediately below the mission progress bar. Persist only diagnostic events (check-in, claim, explicit completion, and failure/block/skip markers) in the log collection.
- Preserve existing 250-entry cap, copy/clear controls, task state machine, selectors, claim confirmation and recovery logic.
- Limitation: progress shows the latest activity only; it is not a scrollable event history.
- Affected file: TPIOSCaoXu.swift.
- Source commit: aed205ee492e7116b405143321f9b9af2767a5af.
- Build/runtime NOT TESTED.


### TD-022 — Evidence-first check-in and mission-card diagnostics

- Status: IMPLEMENTED / NOT RUNTIME VERIFIED.
- Check-in finding: the previous JavaScript used querySelector(), so it could not distinguish absent selector, hidden first match, or duplicate visible matches. The old “not uniquely found” wording overstated what the code knew.
- Decision: count all matching nodes and visible matches; only a single visible match can proceed to the existing HID tap. Log the exact absent/hidden/ambiguous reason. Do not add speculative selector fallbacks.
- Mission lookup finding: matching remains exact/containment-based; no live DOM was supplied to justify broadening it. On final failure, include up to eight visible mission-card titles in the diagnostic log so the next device run provides actionable evidence.
- Lifecycle wording: UIApplication.willResignActiveNotification means the app resigns active state and does not by itself prove Lazada specifically lost foreground. Correct the message without changing pause/resume safety behavior.
- Protected: claim selector/OK verification, task state machine, retry count, timed visit, recovery and completion criteria.
- Search/game/notification/other remain unsupported pending page-specific DOM/actions and completion evidence.
- Affected file: TPIOSCaoXu.swift. Source commits: 599c2d2a18b278117c5af88efb973d481c23a401, e49064982a653b061e517d25b11dd51581739f01.
- Build/runtime NOT TESTED.

- Follow-up source commit e6a7c70876ac1bcbef418c732ceb2933e2c3d4e5: corrected the non-optional dictionary access in the guarded check-in diagnostic path; source re-fetch confirms the final access form.

- Follow-up source commit 4df7258c0647c02a2aa1f2b24d53a3268ceee99b: split the optional DOM-payload guard from the unique-visible-element guard so the diagnostic dictionary is only read after it is safely unwrapped.


### TD-023 — Không coi timed scroll là product-view handler

- Status: RESEARCHED / ROOT CAUSE VERIFIED / IMPLEMENTATION BLOCKED.
- Evidence: missionKind recognizes “view any” as product; supportsTimedVisitHandler accepts product/video. In WebView, .waitingForPage transitions to .scrolling; .scrolling only modifies a generic scroll container's scrollTop, then returns to mission list. No product-card selection, product detail verification, per-product count, or return-to-product-list loop exists.
- Existing productCards payload is text-only; it does not provide actionable href/product identity or verified detail-page state.
- Decision: do not reuse generic scrolling as proof of product views. Do not guess selectors or click arbitrary product-like nodes. Require real task-page and product-detail DOM evidence before implementing a dedicated state machine.
- Required state machine: identify unique visible product links; exclude duplicates/ads/non-product controls; HID tap; verify detail page by URL/DOM; dwell; Back; verify task page restored; repeat with a distinct product until task count met. Only verified detail visits count.
- Search + Product is a separate two-stage task and remains unsupported until its search input/result controls and completion evidence are observed.
- Protected: check-in, claim/OK, generic scroll, timeout/recovery and UI.
- Source unchanged; build/runtime NOT TESTED.


### TD-024 — Manual workflow attachment must be readable before automation changes

- Status: SOURCE AUDIT VERIFIED / VIDEO CONTENT BLOCKED / NO SOURCE CHANGE.
- Primary evidence reference: https://github.com/Truongpink/Tpios/issues/1#issuecomment-7909242818 (attachment `5ebdcc68-3ad2-4bd2-a3e0-4b75c4159dc4`). GitHub API exposes the comment and URL, but the attachment binary is inaccessible to the available GitHub/web retrieval tools.
- Source findings: `missionKind` classifies all current task families; only scroll/product/video pass `supportsTimedVisitHandler`. Both execution paths use generic scrolling. Product has no unique card selection, product-detail navigation verification, per-product dwell/count, or return-and-repeat loop. Search/Game/Notification/Other have no dedicated handlers. `productCards` is text-only diagnostic data.
- Decision: do not infer manual steps from the attachment filename/link. No guessed selectors, coordinates, URLs, dwell times, or completion rules. Require the MP4 to be uploaded directly into the chat for visual inspection.
- After the video is accessible: map each observed action to source state, classify task-specific completion signals, then implement only the verified missing handlers with minimal diffs.
- Preserve check-in unique-visible gate, `.mission-item-btn-claim`, OK confirmation, progress/log, state persistence, timeout/recovery and generic scroll behavior.
- Build/runtime NOT TESTED.


### TD-025 — Video workflow verified; product/store automation requires DOM evidence

- Status: VIDEO SCREEN FLOW VERIFIED / DOM CONTRACT NOT YET VERIFIED / DIAGNOSTIC SOURCE PATCH COMMITTED.
- Source video: GitHub issue comment 7909242818, attachment `5ebdcc68-3ad2-4bd2-a3e0-4b75c4159dc4.mp4`; 362.1 seconds. Full observed sequence documented in `CAOXU_MANUAL_WORKFLOW.md`.
- Product contract observed: open product listing, tap a distinct product card, verify detail page, return to listing, repeat until required count; task progress/claim is the completion authority. Search contract: search button opens prefilled query results, then same product-detail loop. Store contract: open brand directory, visit three distinct store pages, verify task progress.
- Source change: observer now returns missionActions and captures visible image-link metadata/productCandidates; emits a single bounded DOM diagnostic per task/page. No action is taken from these candidates yet.
- Decision: do not implement click selectors or completion counters until device DOM confirms href/card structure, detail-page marker, and distinct product/store identity. This avoids tapping promotional banners, repeating the same item, or falsely claiming completion.
- Preserve existing check-in/claim/OK/recovery and timed-scroll paths. Build/runtime NOT TESTED.


### TD-026 — Resolve native return target by Lazada WebView identity

- Date: 2026-12-22.
- Status: IMPLEMENTED / NOT RUNTIME VERIFIED.
- Context: native return recovery previously required exactly one WKWebView in the foreground app window. This can reject a valid Lazada WebView when the app contains additional WebViews.
- Decision: filter to visible, non-zero WKWebViews in the same window; prefer the unique Lazada WebView matching the previously validated mission-list URL, then a unique Lazada WebView with Back history, then a unique Lazada WebView. Preserve safe abandonment when the result remains ambiguous.
- Evidence: source previously counted all WebViews without checking host or visibility; Apple documents WKWebView's own back-forward list and goBack().
- References: https://developer.apple.com/documentation/webkit/wkwebview ; https://developer.apple.com/documentation/webkit/wkwebview/goback%28%29.
- Consequence: selection is more specific but still requires on-device validation. This does not implement Product/Search/Store task behavior.

### TD-027 — Manual DOM capture as a separate diagnostic mode

- Date: 2026-12-22.
- Status: IMPLEMENTED / NOT RUNTIME VERIFIED.
- Decision: do not infer page selectors from automation logs. Add an explicit manual capture mode, with user-selected event type and a button that snapshots only the currently visible Lazada WKWebView.
- Isolation: stop the periodic observer timer; disable automation; suppress normal appendLog writes while the mode is active. The DOM capture panel shows only structured snapshot records.
- Payload: event/session IDs, timestamp, user event label, page title and path, headings, mission cards, visible interactive controls, product links, images, content nodes and bounded DOM paths/children. Search query is read only from an identified search input.
- Privacy: strip URL query/hash, redact email/phone, omit raw page body text and full HTML, never inspect cookies/web storage/passwords or general form values, cap records at 40, keep data in memory and provide JSON copy. No network upload.
- Safety: no timer polling or synthetic HID; no DOM click, scroll, navigation, claim, or automatic page-type classification. Multiple matching Lazada WebViews produce an error record.
- Consequence: user must tap capture after each manual page transition; event label is selected manually. Snapshot records remain in app memory after ending capture mode and can still be copied; they are cleared when manually deleted, a new capture session starts, or the app process ends.
- Source commits: 69c6c50bcfab2c89537e53ca8293a4d9c05981f6, 27a0cfdfd07e48f0dd6cee5ec4fcff3dfa453be3, cd1c2dfb6dd89b4e75333ea0b50bc97a632b5828, e6bcd6903539cd734be598844e4648f65f2d872e.
- Build/runtime: NOT TESTED.


## CP-28 — DOM capture view discovery across foreground windows

- Date: 2026-12-22.
- Status: IMPLEMENTED / NOT RUNTIME VERIFIED.
- Source review found CP-27 discovery required a selected normal-level root and `webView.url.host.contains("lazada")`. This was an overly narrow assumption: a visible WebView may have another host or a nil URL during navigation. The user's two CP-27 error records do not establish that the search screen is native.
- TPIOS creates its own pass-through overlay window at `.alert + 1`; the capture scan explicitly excludes that overlay and inspects eligible foreground content windows below it.
- Discovery now inventories visible WKWebViews regardless of host, checks ancestor visibility and visible frame area, and selects only one sufficiently large candidate or one clearly dominant candidate (at least 1.5x the next candidate and at least 25% of window area).
- Ambiguous candidates are not evaluated. The error record includes sanitized candidate metadata and foreground-window summaries.
- If no visible WKWebView exists, the JSON includes native hierarchy class/count metadata (view/button/label/text-field/search-bar/scroll-view counts and top class names), without reading displayed text or entered values.
- Privacy: no cookies, web storage, passwords, general form values, raw HTML, or network upload. URL query/hash remain excluded.
- NOT TESTED: Swift compile, build, Actions, install, and live iPhone capture. Actual search screen rendering type remains unverified until the user supplies a CP-28 snapshot.
- Source commit: 3c4e1801189ef2ba0d9534b94309c16a9024063.


### TD-CP29 — Keep workflow gates; fix the failing source compilation

- Status: IMPLEMENTED / BUILD NOT YET VERIFIED
- Evidence: Build run #309 showed successful Objective-C compilation and two Swift errors in TPIOSCaoXu.swift: expression type-check timeout in domCaptureRoots() and obsolete NSStringFromCGRect call.
- Decision: keep the build and backup workflow structure unchanged. The build workflow correctly stops packaging when compilation fails; the backup workflow correctly requires a successful build. Fix the Swift source rather than weakening CI gates.
- Implementation: commit 71b97a42d45ae080b4e56a72a654e919342e4b65 uses typed scene/window intermediates and NSCoder.string(for:).
- Consequence: source fix is committed, but build success remains unverified until the user runs the workflow.


## TD-030 — Native UIKit manual capture fallback (2026-12-22)

- Evidence: CP-28/29 user JSON showed zero visible WKWebViews and a `LAMainViewController` tree with 326 visible native views on Lazada search.
- Decision: retain WKWebView capture; add a separate native hierarchy fallback only when the visible WebView candidate set is empty. If WebViews exist but selection is ambiguous, do not fall back to native and risk capturing the wrong layer.
- Select the largest foreground content window at/below `.normal`; refuse if the next eligible window is within 10% area. This excludes keyboard/alert windows above normal and avoids guessing between similar content windows.
- Bound tree to 180 nodes and depth 8. Include class/frame/visibility, safe visible labels, placeholders, button enabled state, and scroll geometry. Never read UITextField.text or UISearchBar.text.
- No inference from private Lazada class names alone; product/store identity requires captured hierarchy/text/geometry evidence.


## TD-031 — Fix native scroll geometry serialization (2026-12-22)

- Evidence: run #315 Swift compiler errors report `NSStringFromCGSize` and `NSStringFromCGPoint` are obsolete/replaced in Swift.
- Decision: serialize `contentSize` as `width x height` and `contentOffset` as `x,y` using Swift interpolation. These values remain numeric and readable without deprecated Objective-C conversion functions.
- Keep build and backup workflow YAML unchanged: failure occurred in source compilation, not workflow orchestration.
- Remove unused `count` and `controls` locals in the no-claim branch to clear two compiler warnings without changing behavior.
- Post-fix compile remains NOT TESTED; user must manually run the workflow.


## TD-032 — macOS hosted runner scheduling delay (2026-12-22)

- Evidence: TPIOS uses one standard `macos-latest` job with no concurrency group or matrix. Run #316 took 13m51s from creation to cancellation; run #317 was queued at the last check. Earlier successful runs varied from 39s to 5m52s end-to-end.
- GitHub staff (Dec 13, 2026) confirmed elevated macOS demand/capacity peaks cause longer queues and cancellations; official Actions limits documentation independently warns macOS jobs may start more slowly during high demand.
- Decision: treat runner allocation as hosted infrastructure/capacity, not a source-code or YAML defect. Keep `macos-latest` and Xcode 26.6 selection unchanged; changing to `macos-15` is not guaranteed to bypass shared capacity constraints.
- Public status page can remain green while a specific macOS runner pool is short; it does not report capacity by label.
- No workflow/source changes and no dispatch/rerun performed.


## TD-033 — Minimal manual DOM capture payload (2026-12-22)

- Decision: capture only actionable text evidence, not a UIKit view tree. Native output is a flat, deduplicated list capped at 32 records; each record contains kind/text and only useful custom class context, plus enabled state for buttons.
- Decision: WebKit output is screen-type-specific and bounded. Remove discovery dumps, window summaries, geometry, nested descendants, standalone image inventories, broad counts and search input values.
- Preserve event_id/session_id/captured_at/screen_type; keep one session_id per record. Capture failures report a concise reason without attaching diagnostics.
- Privacy: do not read typed text or search query values; sanitize URLs and redact email/phone patterns.
- Automation state machine and task behavior are outside this change and remain untouched.
- Source commit: 09d793c1c967c28080bb377480eee6f5008bfc61. Build/runtime NOT TESTED.

- Follow-up source commit: 9ad8ec15d1675bdc0cb5ea88e8076e944351113a. Native extraction now ignores generic/root-only labels, emits text only when associated with a meaningful custom UI class, and caps traversal at 240 visited views as well as 32 output records.

- Follow-up source commit: 649f31c0c3e7a14bab70063fe6eba8310df899c2. The selected screen label is inserted as a fixed internal string, avoiding an unnecessary JSON serialization path.


## 2026-12-22 — CP-34: Product handler safety gate (implementation blocked pending runtime evidence)

- Starting source blob: 99e8cd5fb25887367a373e4ca5637e8d87086dc8.
- Source commit: 07b6f6a980a1b6d4fc98f6b8f2adc950d871d4fc.
- Root cause VERIFIED in source: `supportsTimedVisitHandler()` routed `product` into the generic timed-visit state machine. That state machine verifies only that the mission list was left, scrolls a generic page, then returns; it does not identify or visit distinct product-detail pages.
- IMPLEMENTED: removed `product` from the generic timed-scroll allowlist. Product tasks now fail closed through the existing unsupported-task path instead of being falsely treated as completed visits. Scroll and video timed visits remain enabled.
- NOT IMPLEMENTED: automatic Product list/detail selection, unique product identity, detail-page confirmation, return-to-list confirmation and distinct-product counting. The current evidence does not contain a verified live DOM/native control mapping for the product listing/detail screens. No selectors, URL patterns or tap coordinates were guessed.
- Search and Store remain unsupported; Native UIKit product browsing remains unsupported. No changes to Check-in, reward claim/OK confirmation, mission progress, recovery, observer or DOM capture.
- Verification: source-level exact replacement and post-write retrieval are required; no Swift build, Actions, install or iPhone runtime test was performed.
- Next evidence: a concise manual capture from the actual product-list and product-detail screens, showing only visible product title, stable product link/identifier (if present), and the actionable card/control relationship. Then implement one verified product visit and return before adding the multi-product loop.
- Build / Actions / release / install / OTA: NOT RUN. User runs the build workflow manually.


## CP-35 — Physical touch recording architecture (2026-12-22)

**Decision:** Prefer an in-process UIKit event observer over DOM click instrumentation for recording real finger actions.

**Evidence:** TPIOS is an injected dylib initialized in the host application process. `CHMTouchBackend.m` constructs and dispatches synthetic HID events through `UIApplication.sendEvent`, but only for DOWN/UP dispatch. No current code observes physical `UITouch` sequences. `TPIOSCaoXu.swift` listens to DOM clicks and captures DOM metadata; it is not a physical touch recorder.

**Candidate implementation:** Observe `UIApplication.sendEvent` in the injected process and capture only the active touch lifecycle. Exclude TPIOS overlay windows and internally generated HID events. Persist normalized coordinates, gesture type, duration/interval, and only directly available target metadata. Never traverse full view hierarchies or inspect DOM.

**Identity limitation:** UIKit view metadata may identify a WebView container rather than a Lazada control. In that case, keep the record coordinate-based and do not infer a target label.

**Replay limitation:** Current backend phase enum supports DOWN/UP only. Tap/hold replay can be evaluated after recording verification; swipe replay requires a separate MOVE implementation and validation. No replay code is approved by this decision.

**Status:** Research decision only; implementation and device verification pending.


### TD-018 — Không cài global touch-event hook khi chưa chứng minh được cô lập an toàn

- Date: 2026-12-22.
- Status: ACCEPTED safety constraint for CP-36.
- Context / VERIFIED evidence: `CHMTouchBackend.m` tạo UIEvent/UITouch tổng hợp và gọi `UIApplication.sendEvent`; `TPIOSController.swift` dùng `TPIOSPassThroughWindow` cho overlay. Một recorder chạm thật trên ứng dụng cần quan sát event pipeline dùng chung.
- Decision: không cài swizzle/hook `UIApplication.sendEvent` cho Touch Recorder cho đến khi có bằng chứng về event pass-through chính xác một lần, nhận diện event HID tổng hợp đáng tin cậy, tương thích với hook khác và vòng đời bật/tắt không gây side effect.
- Alternatives rejected: recorder chỉ ghi chạm trên overlay không đáp ứng yêu cầu ghi thao tác trên Lazada; hook toàn cục hiện tại chưa đạt ngưỡng an toàn.
- Affected files: none. `TPIOSCaoXu.swift`, bootstrap, controller, WebView và touch backend không thay đổi.
- Verification: source inspection only; no build, runtime or device test.


## TD-034 — CHMTouchBackend là replay sink, không phải physical-touch recorder (2026-12-22)

- Status: ACCEPTED for CP-37.
- Evidence: `CHMTouchBackend.h/.m` accepts explicit coordinates and DOWN/UP phases, constructs synthetic UIKit/HID events and dispatches them. It has no physical digitizer input subscription or recording API. `TPIOSAutoClickEngine` is a wrapper around this dispatch path. `manualTargetTaps` is a WebView DOM click listener, not UIKit touch capture.
- Decision: preserve the existing backend as a potential replay sink; do not modify it to pretend it can capture physical touches. Do not add a new global `UIApplication.sendEvent` swizzle until event forwarding, synthetic-event filtering, hook compatibility and lifecycle isolation are proven.
- Replay boundary: DOWN/UP may support tap/hold after valid records exist. Swipe remains out of scope because MOVE is not implemented.
- Protected: Cào xu state machine, observer, DOM, WebView, bootstrap, controller, menu and existing touch dispatch.
- Source implementation: NONE. Build/runtime/device: NOT TESTED.
