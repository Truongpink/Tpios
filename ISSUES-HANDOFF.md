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

## 6. 2026-12-07 — Lazada source audit and implementation handoff

- Starting commit: a9c40278809962f615737fd152bce3dd72671007.
- Ending source commit: 39b408b35039f068eda9e154b787b1096e4a81b4.
- Changed source: TPIOSCaoXu.swift only; subsequent documentation commits append this handoff.
- Source audit: 2,255-line starting source. The DOM snapshot had a placeholder missionScroll={found:false,...}; the task-detail scroll path used window.scrollBy; log UI filtered out automation messages; daily completion state had no persisted day key.
- Implemented: daily local-date key/reset, actual mission-scroll ancestor diagnostics, foreground observer restart (automation remains paused), full log display/copy, three stable bottom scans, task-page scroll-container selection, and explicit completion marker before marking a task complete.
- Issue-001 status: PARTIALLY IMPLEMENTED / NOT VERIFIED. The list scroll algorithm itself still needs live DOM validation. Existing candidate selection and document fallback conditions remain; the new diagnostics should be used to identify the actual container. Do not mark the scroll issue resolved without device evidence.
- Root cause of the historical wrong-scroll symptom: NOT CONFIRMED. No current Lazada runtime DOM or fresh user log was available.
- Task coverage: INCOMPLETE. Source currently supports the generic scroll/visit path and claim path. Other task types are skipped unless a dedicated handler exists. Do not imply all daily tasks are automated.
- Lifecycle: foreground observer restarts when app becomes active. Automation is intentionally not auto-resumed after interruption. No guarantee is made that tasks continue while iOS backgrounds or terminates the process.
- Build/Actions/device tests: NOT RUN. User must run their workflow and test the installed build.
- Next: install/test this commit; capture the new Vùng cuộn nhiệm vụ metrics and task-list logs; verify actual list traversal, check-in, task open/return, claim/OK, daily rollover, and duplicate prevention. Add handlers only for task types whose real DOM/actions and completion criteria are observed.


### CP-12 follow-up — 2026-12-07

- Latest source commit: 4815b304722b3c331057c12eafe3f90281cc6be6.
- Latest source blob: 63897386ffeb45d563c346501c310d074380208a.
- Scroll diagnostics now include clientHeight and scrollHeight, and can identify the document root as the fallback only when the Điểm danh control is not visible.
- If no safe scroller is found or a candidate does not move, automation is paused and explicitly reports that end-of-list was not confirmed.
- Task completion logs no longer describe task completion as a coin claim. The claim scan remains a separate step.


- Final source commit for this checkpoint: c2dcb91c07e99785b971e7c40b28645689e67556.
- Final source blob: 68dd32b5ca4de9f849c8629566d88f71e8fde1af.
- Older persisted task snapshots that have no missionDayKey are reset on first launch of the updated source; this migration is static-reviewed but NOT TESTED on-device.


## 7. 2026-12-07 — CP-13 log cleanup and mission-card discovery

- Source commit: `b22a6f0cb84daa96c2bc5880bee9661ab030d307`.
- Log chính đã được tinh gọn; DOM/HTML/native dumps, URL nội bộ, screen-change chatter và log mỗi lần cuộn không còn được ghi vào log người dùng.
- Mission sync nhận các tiêu đề thẻ hợp lệ theo độ dài và loại metadata, thay vì loại bỏ mọi tiêu đề không chứa từ khóa đã biết. Added count dùng tập khóa tên duy nhất.
- Selector hành động đã thêm `.mission-item-btn` cho các wrapper Lazada quan sát được trong source.
- Current status: IMPLEMENTED / NOT RUNTIME VERIFIED.
- Coverage remains incomplete: task executor chỉ thực thi scroll/visit và claim. Search, product, video, game, notification và các loại khác chưa có handler riêng.
- Next validation: chạy build bằng workflow do người dùng tự kích hoạt; kiểm tra 14 thẻ so với tổng nhiệm vụ đồng bộ, LazMall card, click Thực hiện/Tìm kiếm/Nhận và xác minh claim. Không kết luận click thành công chỉ dựa vào việc selector tìm thấy control.

- Follow-up source commit: `9769120e40fe6028ff5636bbb02492ad4b3b93c2`; removed the remaining Kiếm thêm coordinate/window geometry dump from the normal log.


## 8. 2026-12-08 — CP-14: Mission entry navigation

- Source commit: `2e3ba6e460d6059a784f1a18d692c4be42c9f5d9`.
- Root cause VERIFIED from source + user log: mission-entry code preferred HID tap at the DOM element's center whenever the selector matched exactly once. The saved `missionsPageURL` fallback was reached only when the selector was absent/ambiguous. Runtime hit-test was `WKChildScrollView`, not proof of a button activation.
- Change: load the previously observed and persisted mission-list URL first; if no valid distinct URL exists, invoke the unique visible `.lazcoins-check-in-date` control through DOM click. Removed fixed-coordinate HID from mission-list entry only.
- Confirmation remains observer-driven: the list is accepted only after visible `.mission-item-center` is detected.
- Retry remains bounded to three attempts with a 20-second observation interval.
- NOT TESTED: build, workflow, app installation, live Lazada navigation. User must run the build workflow and verify on device.
- Separate issue: `#lazcoins-check-in-button` was not uniquely found in the supplied runtime log; this commit intentionally leaves check-in behavior unchanged.

## 2026-12-08 — CP-15: Kiếm thêm không mở danh sách

- Starting commit: `1761ae937996c99e1a7de0da491db7b4f65de2fd`.
- Source commit: `332d457eca1b350ee1d1148189c5387edde395e8`.
- Scope: sửa riêng nhận diện và mở control Kiếm thêm; giữ nguyên logic điểm danh, claim, nhiệm vụ và workflow.
- Evidence inspected: ECC Shin Universal v1.0; `TPIOSCaoXu.swift`; các commit lịch sử `0c45a6814f0e5553239a4502f703f2b2678884d6`, `3dd668685b5edcba2b352408b186047ce289c2f1`, `2e3ba6e460d6059a784f1a18d692c4be42c9f5d9`; log runtime do người dùng cung cấp.
- Verified source finding: selector date-card được dùng thay cho nhãn Kiếm thêm; click fallback có thể nhắm div không phải control. Log runtime click DOM (div) không xác nhận điều hướng.
- Implemented: tìm nhãn Kiếm thêm chính xác; chỉ kích hoạt ancestor tương tác; dùng href hợp lệ nếu có; lưu URL danh sách đầy đủ bao gồm query; giữ xác nhận DOM `.mission-item-center`.
- Files changed: `TPIOSCaoXu.swift`, `CAOXU_PLAN.md`, `PROGRESS.md`, `ISSUES-HANDOFF.md`, `TECHNICAL-DECISIONS.md`.
- Build / Actions: NOT RUN theo ràng buộc người dùng.
- Runtime: NOT TESTED. Chưa có DOM runtime mới sau sửa.
- Next: người dùng chạy workflow thủ công, cài bản mới và kiểm tra log; không đánh dấu VERIFIED cho đến khi danh sách thực sự xuất hiện.

## 2026-12-15 — CP-16 follow-up: stale mission URL, DOM click giả và skip không tiến triển

- Source commit: `e75e2fe96367f92cb622069f8ac2feda87a4c21c`.
- Video evidence: 170,8 giây; log cho thấy URL danh sách được thử nhưng giao diện vẫn là trang Xu/Điểm danh; fallback sau đó báo control DOM dạng `div`; cuối cùng dừng sau 3 lần vì không thấy `.mission-item-center`.
- Verified source defect: URL nhiệm vụ được lưu bền qua ngày và không bị xóa ở nhánh reset ngày; retry tiếp tục thử URL cũ. Fallback gọi `target.click()` và báo “đã kích hoạt” dù chưa xác minh điều hướng.
- Verified source defect: phân loại nhiệm vụ unsupported chỉ xảy ra sau khi tìm thấy action control. Khi control không được nhận diện, nhiệm vụ có thể bị giữ ở khâu tìm nút. Trạng thái `scrolled` cũng chưa có giới hạn riêng.
- Implemented: reset route cache khi đổi ngày; route đã lưu chỉ thử một lần; fallback dùng HID tại điểm `elementFromPoint` xác nhận nằm trong control; observer vẫn là nguồn xác nhận duy nhất cho danh sách.
- Implemented: sau scan claim, skip loại không có handler trước khi tìm action; bounded `scrollIntoView` tối đa 3 lần rồi ghi skip, không gán completed.
- Protected: hàm Điểm danh, selector/luồng claim, hộp thoại OK không đổi trong diff.
- Build / Actions / runtime: NOT RUN. Video không cung cấp DOM/HTML, href, event listener hoặc hit-test thật; điểm HID mới cần test trên thiết bị.
- Status: IMPLEMENTED / NOT VERIFIED. Không đóng ISSUE-001 cho đến khi `.mission-item-center` thực sự xuất hiện và nhiệm vụ có handler được chạy/verify.


## 2026-12-15 — CP-17: Video-first task-page scrolling defect

- Starting commit: `b5ab603f6af1faaec003c7620d7ea4c1d52b506d`.
- Source commit: `00280a9ef81f109a25ae78f5e90d82560d9b0432`.
- Video evidence: 170.8-second recording shows the mission list, then a PUMA store task page. The reward row visibly shows 600 coins and “Nhận”; the recording ends on that page without a visible return to the mission list.
- Root cause VERIFIED in source: `driveAutomation(in:)` rejected the detail-page URL during `.scrolling`, since only `.waitingForPage` and `.returning` bypassed the mission-list URL guard. The state machine therefore never executed its scrolling timer or transitioned to return.
- Implemented: allow `.scrolling` through the URL guard. One-line source change only.
- Protected: check-in method, list claim selector/flow, OK dialog handling, task classifier, and workflows were not changed.
- Build / Actions / install / runtime: NOT RUN.
- Remaining uncertainty: video does not expose DOM for the detail-page “Nhận” control. No claim is made that the 600-coin reward was collected. If the list card does not expose a claim control after returning, inspect a new screen recording and add only a uniquely identifiable detail-page claim handler.

## 2026-12-15 — CP-18: Voucher popup blocks automation; partial task-handler expansion

- Source commits: `8dcbe79c031f06d357d8d4d615cf49a392ddc3e8` and `7a20ed842e55cdc262bdd97e16f45c362a528190`.
- User evidence: screenshot IMG_0429.jpeg shows an “Exclusive Voucher” overlay with a visible X close affordance; automation did not dismiss it and remained blocked.
- Source root cause VERIFIED: the observer had no voucher-popup detection/close path. The task classifier had kinds beyond scroll, but both WebView and native execution guards accepted only scroll (apart from claim), so product/video/search/game/notification tasks were rejected.
- IMPLEMENTED: visible Exclusive Voucher heading detection; search popup container for a unique explicit X/close/dismiss candidate; HID DOWN/UP with cooldown; pause normal mission processing until popup disappears. No blind tap when candidate is absent/ambiguous.
- IMPLEMENTED: timed visit/scroll/return path now accepts product and video kinds in both WebView and native execution.
- Still BLOCKED/unsupported: search, game, notification, and other task kinds need actual task-page DOM/action and completion evidence before safe dedicated handlers can be added.
- Protected: check-in, list claim selector/flow, OK dialog and existing mission navigation/return logic.
- Build / Actions / install / runtime: NOT RUN. Popup DOM selector and timed visit behavior are NOT VERIFIED on device.
- Next: user runs the existing build workflow manually and records a short screen video showing the voucher popup and at least one product/video task. Do not claim popup closure or task completion until confirmed by the device.
## 2026-12-15 — CP-19: Prevent indefinite stalls on popups and task pages

- Source commits: 8c25f9f590c767a65eed95e34dae9983fc96da25 and 56f7e416bcf9641f4c59d85b81a238539e4c89ff.
- Root cause VERIFIED in source: missing/ambiguous popup close path returned while blocking task processing; WebView return confirmation could wait indefinitely when the page URL did not return to the mission-list URL; native missing-scroll and missing-route paths could also retain the current task.
- IMPLEMENTED: no-X/ambiguous popup invokes shared recovery; WebView task-page wait timeout 25s; Back then validated list URL fallback; one retry at 12s and abandon after 25s without list confirmation; native missing-scroll timeout 25s; invalid scroll enters return; missing native WebView/route releases current task.
- Safety: no blind close tap; task timeout is skipped/attempted, never marked completed; check-in/claim/OK path not intentionally modified.
- NOT TESTED: Swift build, Actions, install, and live runtime. Need device video to verify popup fallback, Back-less page fallback, and that next mission begins after return.
- Follow-up source commit 47254bb0fc65867c31616d99fc095b024fcdbc4c: popup recovery also works before a task is selected; one mission-list reload is attempted for an overlay on the list, and Back/validated list URL is used for a popup on another page.
- Follow-up source commit e49d46fa07ac47923db8259627fa0e16f2e6c9ea: no-Back path now waits 25 seconds before reloading the validated mission-list URL, rather than immediately navigating.

## 2026-12-15 — CP-20: Product/video rejected by selection gate

- Root cause VERIFIED: WebView `.selecting` used `guard kind == "scroll"` despite the shared timed-visit helper already supporting `scroll`, `product`, `video`.
- Fixed in `9e6b4b0914041680c4ea4420bcc30aa8db122e69`: selection now calls `supportsTimedVisitHandler(for:)`.
- Product/video can now enter the existing timed visit flow; exact task completion conditions are not yet verified.
- Search/game/notification/other remain without dedicated handlers pending real task-page DOM and success criteria. Scroll card lookup still needs runtime evidence for three failed attempts.
- NOT TESTED: compile/build/Actions/install/live device.


## 2026-12-15 — CP-21: Separate Tool progress and diagnostic log

- Starting source blob: 663ed2ff31cc9b5bd7cd0c335bf7126a559c66a3.
- Source commit: aed205ee492e7116b405143321f9b9af2767a5af.
- Changed: TPIOSCaoXu.swift adds a latest-step progress label directly below the mission progress bar and filters persisted logs to check-in/claim/completion and diagnostic failure/block/skip events.
- Preserved: task execution state machine, selectors, claim/OK verification, timeout/recovery paths, and existing log copy/clear controls.
- Verification: fetched the committed source and inspected the new UI elements, layout frames, message routing, filter, and tuck visibility list.
- Build / Actions / install / runtime: NOT RUN. The UI layout and filter behavior require device verification.
- Note: progress is a latest-step display, not a multi-line history. Log remains capped at 250 events.


## 2026-12-15 — CP-22: Check-in and mission lookup diagnostic follow-up

- User runtime log: check-in selector not uniquely found; Product/Scroll mission cards failed after three attempts; repeated app foreground-loss messages; Search/Other/Game/Notification skipped as unsupported.
- Verified source issue: check-in diagnostic used document.querySelector() and could not distinguish absent selector, hidden element, or multiple visible matches. The log text was therefore imprecise.
- Implemented: count all matching check-in nodes and visible nodes; only exactly one visible node proceeds to the unchanged HID tap. Log now reports absent / hidden / multiple-visible distinctly.
- Implemented: failed mission-card lookup now includes up to eight visible DOM mission titles in the final diagnostic log. Matching was not broadened without actual DOM evidence.
- Implemented: lifecycle log wording now describes TPIOS resigning active state; the notification alone does not prove Lazada itself lost foreground.
- Protected: claim selector, OK confirmation, automation state machine, retry limits, timed visit, recovery, completion semantics.
- Search/Game/Notification/Other remain BLOCKED pending real task-page DOM, actionable controls and verified completion signals.
- Source commits: 599c2d2a18b278117c5af88efb973d481c23a401, e49064982a653b061e517d25b11dd51581739f01.
- Build / Actions / install / runtime: NOT TESTED. Next: user-run build and device test; return the new check-in reason and failed-card DOM-title evidence.

- Follow-up source commit e6a7c70876ac1bcbef418c732ceb2933e2c3d4e5: corrected the non-optional dictionary access in the guarded check-in diagnostic path; source re-fetch confirms the final access form.

- Follow-up source commit 4df7258c0647c02a2aa1f2b24d53a3268ceee99b: split the optional DOM-payload guard from the unique-visible-element guard so the diagnostic dictionary is only read after it is safely unwrapped.


## 2026-12-15 — CP-23: Product task opens but does not select products

- User-reported symptom: after entering “View any two deals”, automation does not choose a product to open/view.
- Source root cause VERIFIED: task classifier routes “view any” to product, but the only handler is generic timed visit. `.waitingForPage` enters `.scrolling`; `.scrolling` adjusts a generic scroll container and returns to the mission list. There is no product card selection or detail-page visit loop.
- Existing `productCards` diagnostic records text only and is insufficient to identify safe clickable product targets.
- BLOCKED: no actual DOM/screen recording from the Lazada task page or product detail page is available. Do not invent selectors, direct-click JavaScript, or fixed coordinates.
- Next evidence needed: a short screen recording showing the task page after it opens, visible product cards, tapping one product manually, the product detail page, and return to the task page; alternatively provide a DOM diagnostic captured from those screens. User has no PC; collect through the iPhone workflow/UI only.
- After evidence: implement dedicated product-browse state machine with unique product selection, HID tap, detail-page verification, dwell, Back, return verification and distinct-product counter. Search + Product requires a separate search stage and remains unsupported.
- Protected: check-in, claim selector/OK flow, generic scroll, recovery/timeouts, progress and log UI.
- Source changes NONE. Build / Actions / install / runtime NOT TESTED.


## 2026-12-21 — CP-24: Manual Lazada workflow video received but not retrievable

- User supplied GitHub issue comment https://github.com/Truongpink/Tpios/issues/1#issuecomment-7909242818 with attachment URL https://github.com/user-attachments/assets/5ebdcc68-3ad2-4bd2-a3e0-4b75c4159dc4.
- GitHub API confirms the comment and attachment reference. The binary video is inaccessible through the current connector/web retrieval environment. Do not claim the video was watched or transcribed.
- Current source audit confirms the CP-23 Product defect and broader gaps: Product/Video/Scroll share generic timed-scroll; Search/Game/Notification/Other have no dedicated handlers; product diagnostic only records text and cannot safely select a product.
- Check-in, claim/OK, progress/log and recovery source paths were inspected and are protected pending video-based review.
- No source code changed. Reason: the user's primary manual workflow evidence is not yet readable; implementing full task automation without it would violate ECC Verify First–Act Second and risk guessed behavior.
- Required next step: upload the MP4 directly into the ChatGPT conversation. Then inspect the full sequence, save a step-by-step workflow document in the repo, map each task to the current state machine, implement evidence-backed fixes and append the next checkpoint.
- Build / Actions / install / runtime NOT TESTED.


## 2026-12-21 — CP-25: Video decoded; Product/Search/Store DOM evidence remains needed

- The MP4 attachment in issue comment 7909242818 was successfully downloaded with the GitHub user-content download tool and reviewed. It is 6:02 minutes. See `CAOXU_MANUAL_WORKFLOW.md` for the observed sequence and timestamps.
- VERIFIED: View any two deals requires two distinct product-detail visits; search tasks open a prefilled query and require N product-detail visits; “Xem 3 gian hàng giảm Xu xịn” visits three different brand stores. Timed visits, Merge Boss/GogoMatch, Check-in and notification tasks are also listed in the workflow document.
- CP-25 source change adds DOM diagnostic evidence for visible image links/product candidates and returns mission action metadata. It does not auto-click or alter mission state.
- Remaining blocker: actual Lazada WebView href/class/detail/store identity from runtime is not present in the video. Collect the bounded `DOM NHIỆM VỤ` log on a device run before implementing the task-specific click loop.
- Build / Actions / install / runtime NOT TESTED.


## 2026-12-22 — CP-26 handoff

- Starting commit: 748392ec1b188ed7bf8742e60e9fc61dbba09117.
- Source commit: 71844ca830e171614e5d568bf391327a112b8ce2.
- Changed source: TPIOSCaoXu.swift only. Changed documentation: CAOXU_MANUAL_WORKFLOW.md, CAOXU_PLAN.md, PROGRESS.md, TECHNICAL-DECISIONS.md, and this handoff.
- VERIFIED: Product/Search/Store behavior remains unimplemented despite CP-25 video analysis. Product currently shares generic timed-scroll; Search/Store have no dedicated handlers.
- IMPLEMENTED: native return WebView resolution now prefers Lazada identity and validated mission-list/back-forward state; ambiguity still stops safely.
- Internet sources: Apple WKWebView and goBack documentation (linked in TD-026).
- Build / Actions / install / device runtime: NOT RUN.
- Next: continue video-first task-state-machine design. Product must open N distinct details, verify each detail page, return to the originating list, and count only confirmed distinct products. Search must first enter the prefilled result page. Store must visit three distinct store identities. Do not infer selectors or success from titles alone.

## 2026-12-22 — CP-27 handoff: manual DOM capture

- Starting source: CP-26 main HEAD 87c23a6c5a1424241f48e06809fada15370731a1.
- Source commits: 69c6c50bcfab2c89537e53ca8293a4d9c05981f6, 27a0cfdfd07e48f0dd6cee5ec4fcff3dfa453be3, cd1c2dfb6dd89b4e75333ea0b50bc97a632b5828, e6bcd6903539cd734be598844e4648f65f2d872e.
- Implemented a manual-only DOM capture mode in TPIOSCaoXu.swift; no automation action is invoked by the capture button.
- Capture types: mission list, product list, product detail, search results, store.
- Capture mode stops the two-second observer timer and suppresses normal operational logs. It records only explicit snapshots requested by the user.
- JSON is copied through the iOS pasteboard. Session records remain in app memory after capture mode ends and can still be copied; they are cleared when manually deleted, a new session starts, or the app process ends. Maximum 40 snapshots.
- Privacy limits: no cookies/storage/passwords/general form values; email/phone redaction; URL query/hash removed; no full HTML/body dump; no server upload.
- NOT TESTED: compile/build/Actions/install/device runtime. No claim that the capture UI or DOM payload has been verified on the iPhone.
- Next: user runs the build workflow manually, opens Lazada, records each screen type and copies the JSON output. Use that evidence to implement only confirmed selectors and navigation.


## 2026-12-22 — CP-28 handoff: broadened DOM view discovery

- Starting source: CP-27 main HEAD b47f862080154d54673592bfc894e8548a428839.
- VERIFIED root cause in source: CP-27 searched only the chosen normal-level root and accepted WKWebViews only when URL host contained `lazada`. This can miss a WebView with a different host, a temporarily nil URL, or content in another foreground window. The two supplied capture errors do not prove the search screen is native.
- VERIFIED architecture: TPIOS uses a dedicated pass-through overlay window at `.alert + 1`; the capture scan excludes the overlay and searches content windows below it.
- Implemented in `TPIOSCaoXu.swift`, commit 3c4e1801189ef2ba0d9534b94309c16a9024063: enumerate foreground content windows, inspect visible WKWebViews independent of host, select only a unique large/dominant candidate, and refuse ambiguous selection.
- If no WebView is found, capture error now includes native view hierarchy class/count summary. No visible labels/text, search query, or input values are read in this fallback summary.
- Successful WebView capture includes discovery metadata; URL query/hash stripping and existing DOM payload privacy bounds remain.
- NOT TESTED: Swift compile/build/Actions/install/device runtime. Do not report the actual search screen as native or WebView until CP-28 JSON is returned from the iPhone.
- User verification: manually open the search screen, choose “Kết quả tìm kiếm”, tap “Ghi nhận DOM màn hình này”, then copy JSON. No automation start/tap/scroll/claim is involved.


## 2026-12-22 — CP-29 handoff: Swift compile repair / workflow audit

- Verified failing run: Build TPIOS dylib #309, run ID 50929863307, commit 13584b9222be20383d5a6ee23771018492cfac22. Objective-C compile passed; Swift compile failed.
- Exact blockers: type-check timeout in domCaptureRoots() connected-scene/window expression; NSStringFromCGRect unavailable in current Swift. Warnings elsewhere were not fatal.
- Fixed in source commit 71b97a42d45ae080b4e56a72a654e919342e4b65: explicit typed scene/window enumeration; NSCoder.string(for:) for frame metadata; removed unused native summary counters.
- Audited .github/workflows/build.yml and .github/workflows/backup-release.yml: no YAML defect identified. Build package/upload steps were skipped because compilation failed; backup workflow intentionally blocks release without a successful build. No workflow edits needed.
- No Actions dispatch/rerun, release, install or runtime test was performed. Next: user manually runs Build TPIOS dylib and shares result if it still fails.

- Follow-up source commit 82ba542ba6c0fc7446ff94cdcd2338b353c479f7 removes two unused local counters reported by the same build log. No automation behavior change; build remains NOT TESTED after both commits.


## 2026-12-22 — CP-30 handoff: native UI capture

- Source change: `TPIOSCaoXu.swift` adds manual native UIKit hierarchy capture when no visible WKWebView is found.
- Existing WebKit DOM capture path remains intact; ambiguous WebView selection remains a safe error.
- Native snapshot fields: `capture_mode`, `root_controller`, `window_class`, `discovery`, `native_view_hierarchy` (bounded hierarchy).
- Privacy: no typed text/search values, no cookies/storage/tokens, email/phone redaction; no full HTML or server upload.
- No automation side effects: no tap, scroll, navigation, or reward claim.
- NOT TESTED: Swift build, Actions, install, device runtime. Do not dispatch/rerun Actions; user runs build manually.
- Next evidence: user manually opens the Lazada search result screen, selects `Kết quả tìm kiếm`, taps `Ghi nhận DOM màn hình này`, then copies JSON. Inspect the actual parent/child structure and labels before classifying any cell as a product card.


## 2026-12-22 — CP-31 handoff: Swift compiler repair

- Failed run: Build TPIOS dylib #315, ID `50973629889`, commit `5d912f0be805c679654b24d093408c4bc5ad7e31`.
- Failed job: `build`, job ID `157364770291`; Objective-C compile passed, Swift compile failed.
- Fatal lines: `TPIOSCaoXu.swift:2913` (`NSStringFromCGSize`) and `:2914` (`NSStringFromCGPoint`), both obsolete in current Swift.
- Fix: use interpolated numeric strings for scroll content size and offset; remove two unused locals flagged in same compile.
- Workflow YAML inspected; no changes required. No Actions dispatch/rerun, release or install performed.
- Next: user manually runs Build TPIOS dylib. If another compiler error appears, share the new run result/log for evidence-based follow-up.


## 2026-12-22 — CP-32 handoff: macOS runner queue

- User-reported: job waits at `Job is waiting for a hosted runner` then reports it is about to start on a hosted runner.
- VERIFIED: `.github/workflows/build.yml` has one `runs-on: macos-latest` job, no concurrency group and no matrix. No YAML issue identified.
- VERIFIED: run #316 (`50974201846`) created `04:41:23Z`, cancelled `04:55:14Z` (13m51s total); run #317 (`50976255968`) remained queued at last API inspection. Historical end-to-end durations vary widely.
- GitHub staff confirmed increased demand and capacity peaks for Mac runners; docs warn macOS starts may be slower at high demand. Status page reported Actions operational but has no per-label runner capacity indicator.
- Action: no code/workflow modification. Wait for current run to acquire a runner; if it is cancelled before any step with a hosted-runner acquisition/capacity annotation, record that evidence and avoid repeated immediate retries. Do not change runner labels without a compatibility/capacity test.
- NOT TESTED: final state of #317 beyond last API snapshot; no dispatch/rerun/build/release/install performed by this investigation.


## 2026-12-22 — CP-33 handoff: DOM payload bloat

- User-provided native capture showed excessive repeated UIKit wrappers, geometry, window summaries and duplicate session metadata.
- VERIFIED source cause: CP-30 serialized a bounded but still verbose native view hierarchy and attached discovery summaries to both native and WebKit records.
- IMPLEMENTED in source commit 09d793c1c967c28080bb377480eee6f5008bfc61: flat native text/control evidence (max 32); screen-type-specific WebView evidence with bounded arrays; concise errors; no discovery dump or hierarchy/geometry metadata.
- Privacy: text field/search bar values and Web input values are not read; URLs are sanitized; email/phone patterns are redacted.
- Automation handlers, navigation, tap/scroll and claim behavior were not modified.
- NOT TESTED: compile/build/Actions/install/device runtime. User runs the workflow manually; do not dispatch/rerun Actions.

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


## CP-35 — Handoff: replace DOM guessing with physical touch recording (2026-12-22)

### Verified
- Current repository HEAD/tree: `18c9b0e532491902c4d3909547a9254879bbfd3c`.
- ECC Shin Universal v1.0 was read before review.
- TPIOS is an injected dylib running inside the host app process.
- Existing HID backend emits synthetic DOWN/UP events; it does not record physical finger input.
- Existing `manualTargetTaps` is a WebView DOM click listener and does not satisfy the new requirement.

### Architecture / risk
An observer around `UIApplication.sendEvent` is a plausible in-process recorder. It must ignore touches landing on TPIOS overlay windows and avoid recording TPIOS-generated synthetic touches. Target metadata must be limited to the directly touched UIKit view; WebView content may not expose a specific button/product without DOM access.

### Current status
Research only. No code changed, no build dispatched, no build result claimed, no device test performed. Existing stable Cào Xu behavior remains untouched.

### Next checkpoint
Add a minimal Start/Stop recorder and export exactly one touch record. Verify with one physical tap in Lazada on the user's iPhone. Only after that evidence exists should the project add multi-step capture or replay. Swipe replay is deferred because the current HID backend has no MOVE phase.


## 2026-12-22 — CP-36: Touch Recorder blocked by event-pipeline isolation risk

- Starting main: `33570b2915d52c194702f71fa2d6dc3a2d738d08` (fresh source files inspected from `main`).
- ECC: Universal v1.0 read.
- Evidence: `CHMTouchBackend.m` constructs synthetic UIKit touch events and calls `UIApplication.sendEvent`; it also sends HID events using a dedicated sender ID. `TPIOSController.swift` uses `TPIOSPassThroughWindow` for the overlay.
- Finding: capturing physical touches on Lazada requires observing the shared UIKit event pipeline. Current source does not prove a collision-free hook, reliable physical-vs-synthetic event filter, or safe install/remove lifecycle.
- Decision: stop before source modification. Do not add a global hook/swizzle or an overlay-only substitute that would falsely claim to record Lazada touches.
- Files changed in source: none. Stable Cào xu paths remain untouched.
- Build / Actions / install / device: NOT RUN.
- Status: RESEARCHED; implementation BLOCKED by safety gate; runtime NOT TESTED.
- Reopen only with a demonstrably isolated event-observation design and evidence that original events are forwarded exactly once and synthetic HID events are excluded.


## 2026-12-22 — CP-37: Reuse CHMTouchBackend as replay sink; recorder input remains blocked

- ECC Shin Universal v1.0 re-read from `main` before review.
- VERIFIED: `CHMTouchBackend.h` exposes only `dispatchPoint:phase:error:` and the phase enum contains DOWN/UP. `CHMTouchBackend.m` creates a synthetic `UITouch`/`UIEvent`, calls `UIApplication.sendEvent`, then dispatches the HID parent event. It is an output/dispatch backend, not a physical-touch input recorder.
- VERIFIED: `TPIOSAutoClickEngine.dispatchTouch(at:down:)` is a thin wrapper around `TPIOSCHMTouchDispatch`; it sends DOWN/UP and does not capture finger input.
- VERIFIED: `TPIOSCaoXu.swift`'s `manualTargetTaps` comes from a WebView JavaScript `document` click listener. It can describe selected DOM click targets, but it is not a UIKit physical-touch sequence and does not provide the required native touch lifecycle/normalized screen coordinates.
- VERIFIED: the repository already contains several independent method-swizzling hooks (including location, network, presentation, cart and ad paths). No existing `UIApplication.sendEvent` recorder was found in repository search. Adding a new global event hook without runtime proof would create a shared event-pipeline regression risk.
- ARCHITECTURE DECISION: `CHMTouchBackend` is suitable as a possible replay sink for recorded DOWN/UP actions, but it cannot provide the recorder's input. Swipe replay remains unsupported because the backend has no MOVE phase. The source does not currently provide a proven safe way to observe physical Lazada touches while excluding synthetic HID events and forwarding every original event exactly once.
- SAFETY DECISION: STOP before source-code changes. Do not add a global hook/swizzle, do not alter `CHMTouchBackend`, bootstrap, controller, WebView, Cào xu state machine or menu. Do not substitute DOM click logging or overlay-only recording and claim it records physical Lazada touches.
- Source changes: NONE. Stable Cào xu paths remain untouched.
- Build / GitHub Actions / release / install / device test: NOT RUN.
- Status: RESEARCHED; recorder IMPLEMENTATION BLOCKED; replay-sink reuse CONDITIONALLY FEASIBLE; runtime NOT TESTED.
- Reopen only after an isolated physical-touch observation mechanism is demonstrated to filter generated HID events and preserve original event delivery exactly once. Then implement Start/Stop + one-record export and verify on iPhone before replay.
