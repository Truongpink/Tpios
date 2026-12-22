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

## 7. Lazada daily automation update — 2026-12-07

- Source commit: 39b408b35039f068eda9e154b787b1096e4a81b4.
- Source blob: TPIOSCaoXu.swift = 11117254c351c6df4bd4fe27eebbc6df7ab729aa.
- RESEARCHED: current automation flow, daily state persistence, observer lifecycle, mission DOM discovery, scroll handling, claim verification and task-kind classification.
- IMPLEMENTED: local-day task-state rollover; mission-scroll diagnostics; three stable end-of-list scans; targeted task-page scroll-container selection; complete automation logs in panel/copy; foreground observer restart with automation remaining paused; explicit completion-marker requirement.
- NOT TESTED: Swift build, GitHub Actions, app install, live Lazada DOM, actual check-in, multi-task execution, claim/OK dialog, dynamic list loading, and next-day runtime behavior.
- Runtime status remains NOT VERIFIED. Source commits do not prove the feature works on-device.
- Known scope limit: only generic scroll/visit tasks and claim flow have automation paths. Search, product, video, game, notification and other task types still need dedicated handlers and completion criteria.
- iOS lifecycle limit: background suspension or process termination prevents guaranteed continuous WebView automation. Foreground observation restarts after return, but the automation does not auto-resume an interrupted action.


- CP-12 follow-up commit: 4815b304722b3c331057c12eafe3f90281cc6be6; source blob: 63897386ffeb45d563c346501c310d074380208a.
- Scroll diagnostics now include clientHeight/scrollHeight and report document fallback only when the Điểm danh control is no longer visible. Missing/stuck scroll containers pause safely rather than reporting end-of-list.
- Completion log wording now distinguishes task completion from the separate coin-claim action.


- Final CP-12 source commit: c2dcb91c07e99785b971e7c40b28645689e67556; blob: 68dd32b5ca4de9f849c8629566d88f71e8fde1af.
- Legacy saved state without a day key is now treated as stale and reset, preventing unknown historical completion flags from carrying into the new daily queue.


## 2026-12-07 — CP-13: Log và nhận diện thẻ nhiệm vụ Lazada

- Source: commit `b22a6f0cb84daa96c2bc5880bee9661ab030d307`.
- Log chính đã loại bỏ dump DOM/HTML, URL nội bộ, thay đổi màn hình, số liệu cuộn và log từng lần cuộn; giới hạn lịch sử 250 dòng.
- Đồng bộ thẻ nhiệm vụ không còn phụ thuộc hoàn toàn vào từ khóa nhiệm vụ đã biết; số nhiệm vụ mới tính theo khóa duy nhất và không âm.
- Selector hành động đã bổ sung `.mission-item-btn`.
- Chưa có build hoặc runtime test. Handler hiện có vẫn giới hạn ở scroll/visit và claim; các loại search/product/video/game/notification chưa được tự động hóa chuyên biệt.

- Source follow-up commit: `9769120e40fe6028ff5636bbb02492ad4b3b93c2` (removed remaining verbose tap-geometry log).


## 2026-12-08 — CP-14: Khắc phục tự mở danh sách nhiệm vụ

- Source commit: `2e3ba6e460d6059a784f1a18d692c4be42c9f5d9`.
- Đã xác định nhánh cũ ưu tiên HID tọa độ dù URL danh sách đã được lưu; log hit-test `WKChildScrollView` không xác nhận chạm đúng control.
- Đã đổi thứ tự: URL danh sách đã xác nhận trước, click DOM là dự phòng, không dùng HID tọa độ cố định để mở danh sách.
- Chỉ xác nhận vào danh sách khi observer thấy `.mission-item-center`.
- Chưa build/chạy workflow/chạy trên thiết bị. Lỗi selector điểm danh `#lazcoins-check-in-button` vẫn là vấn đề riêng, không được xử lý trong commit này.

## 2026-12-08 — CP-15: Khôi phục đúng control Kiếm thêm

- Source commit: `332d457eca1b350ee1d1148189c5387edde395e8`.
- Root cause VERIFIED from source/history: selector `.lazcoins-check-in-date` đã thay thế nhận diện nhãn “Kiếm thêm”; fallback gọi click trên chính div khi không có ancestor tương tác. User log ghi `click DOM (div)` và không có danh sách được xác nhận.
- Đã chuyển nhận diện về nhãn chính xác “Kiếm thêm” / “Kiếm thêm xu”, yêu cầu ancestor tương tác; không còn click div chung.
- Thêm điều hướng theo href Lazada nếu có và lưu URL đầy đủ của trang danh sách đã xác nhận để giữ query string.
- Xác nhận thành công vẫn dựa trên `.mission-item-center`.
- Chưa build, chưa chạy Actions, chưa cài/test thiết bị. Runtime DOM thực tế vẫn cần xác minh.

## 2026-12-15 — CP-16: Mission entry và skip an toàn

- Source commit: `e75e2fe96367f92cb622069f8ac2feda87a4c21c`.
- Video 170,8 giây cho thấy thử URL danh sách nhưng giao diện vẫn ở trang Xu/Điểm danh; sau đó fallback log “control DOM (div)” và hết 3 lần mà không thấy danh sách.
- Sửa route cũ: xóa `missionsPageURL` và `missionsPageNavigationURL` khi sang ngày mới; chỉ thử URL lưu một lần rồi chuyển sang control hiện tại.
- Fallback mở Kiếm thêm chuyển từ synthetic `target.click()` sang điểm chạm nằm trong control được xác minh bằng `elementFromPoint`, gửi HID DOWN/UP và tiếp tục chờ `.mission-item-center`.
- Sau khi quét claim, nhiệm vụ không thuộc handler `scroll` được skip ngay với lý do; lặp `scrollIntoView` tối đa 3 lần rồi skip, không đánh dấu hoàn thành.
- Giữ nguyên hàm Điểm danh, selector/luồng claim và hộp thoại OK.
- IMPLEMENTED / NOT TESTED: chưa compile/build, chưa chạy Actions, chưa cài hoặc test runtime. Không tuyên bố Kiếm thêm đã mở thành công cho đến khi thiết bị xác nhận DOM danh sách.


## 2026-12-15 — CP-17: Video-first audit of task detail navigation

- Source commit: `00280a9ef81f109a25ae78f5e90d82560d9b0432`.
- Video reviewed: `IMG_0427_compressed.mp4`, 170.8 seconds. It shows the mission list opening, then a PUMA store task page; the reward row shows 600 coins and a visible “Nhận” control near the end. The recording ends before a return to the mission list or a confirmed claim.
- VERIFIED source defect: the URL guard in `driveAutomation(in:)` returned early during `.scrolling` because the detail-page URL differs from `missionsPageURL`. Thus the configured task-page scroll duration and transition to `.returning` could not run.
- IMPLEMENTED: allow `.scrolling` through that guard. No changes to check-in, list claim, OK-dialog, task classification, or workflows.
- NOT TESTED: build, Actions, install, and live runtime. Do not mark the task-page scroll/return or 600-coin claim VERIFIED until a post-change screen recording confirms them.

## 2026-12-15 — CP-18: Voucher popup and additional timed-visit types

- Source commits: `8dcbe79c031f06d357d8d4d615cf49a392ddc3e8` and `7a20ed842e55cdc262bdd97e16f45c362a528190`.
- IMPLEMENTED: detect the visible “Exclusive Voucher” heading; search the containing popup for exactly one explicit X/close/dismiss control; send HID DOWN/UP with a 2.5-second retry cooldown; hold mission processing until a later observer pass confirms the popup is gone. Ambiguous/missing close controls are not tapped.
- IMPLEMENTED: allow `product` and `video` tasks to use the existing timed visit/scroll/return state machine alongside `scroll` in both WebView and native paths.
- NOT IMPLEMENTED: task-specific search, game, notification, and generic-other interactions. They remain safely skipped because their required action and success criteria are not established by current source/runtime evidence.
- Protected: check-in, claim selector/flow, OK dialog, and existing list-entry/return logic.
- NOT TESTED: Swift build, Actions, install, and live device runtime. Popup DOM and close-button selector remain to be confirmed on Lazada.
## 2026-12-15 — CP-19: Automatic recovery watchdog

- Source commits: 8c25f9f590c767a65eed95e34dae9983fc96da25 and 56f7e416bcf9641f4c59d85b81a238539e4c89ff.
- IMPLEMENTED: missing/ambiguous Exclusive Voucher X now invokes recovery instead of holding the observer indefinitely. No random tap.
- IMPLEMENTED: WebView waiting-for-task-page timeout at 25 seconds; return uses WebView Back or validated mission-list URL. If the list is not confirmed, retry saved URL once at 12 seconds and release the task after 25 seconds.
- IMPLEMENTED: native missing-scroll-container timeout at 25 seconds; invalid scroll view returns; missing WebView/route abandons the current task instead of locking the state machine.
- Current task is recorded as attempted/skipped, never completed solely due to timeout.
- Protected: check-in, .mission-item-btn-claim, OK dialog and intentional timed visit duration.
- NOT TESTED: compile/build, Actions, install, live device. Runtime proof is still required.
- Follow-up source commit 47254bb0fc65867c31616d99fc095b024fcdbc4c: added recovery when a popup appears before a task is selected; reload the mission list once if the overlay blocks the list, or navigate Back/list URL if outside a selected task.
- Follow-up source commit e49d46fa07ac47923db8259627fa0e16f2e6c9ea: no-Back WebView pages now wait 25 seconds before loading the validated mission-list URL.

## 2026-12-15 — CP-20: Product/video selection gate fixed

- Source commit: `9e6b4b0914041680c4ea4420bcc30aa8db122e69`.
- Fixed hard-coded scroll-only gate in WebView selection. It now uses the shared timed-visit capability check, which includes scroll/product/video.
- Product/video use the existing timed-visit flow, but task-specific requirements (e.g. two product views) remain NOT VERIFIED.
- Search/game/notification/other still need dedicated handlers based on observed page controls and completion signals. Not implemented by guessing.
- Scroll three-attempt card lookup issue remains for device/DOM verification.
- Build and runtime NOT TESTED.


## 2026-12-15 — CP-21: Tách Tiến trình Tool và Log chẩn đoán

- Source commit: aed205ee492e7116b405143321f9b9af2767a5af.
- Đã thêm nhãn tiến trình ngay dưới thanh tiến độ nhiệm vụ; mỗi thông báo hoạt động cập nhật trạng thái mới nhất.
- Log được lọc: giữ Điểm danh, Nhận xu, xác nhận hoàn thành và lỗi/chặn/bỏ qua; thông báo hoạt động thông thường không còn được lưu.
- Giữ giới hạn log 250 dòng và nút sao chép/xóa log.
- Không đổi logic thực hiện nhiệm vụ.
- Build/runtime NOT TESTED.


## 2026-12-15 — CP-22: Cải thiện chẩn đoán Điểm danh và thẻ nhiệm vụ

- IMPLEMENTED: đếm toàn bộ phần tử #lazcoins-check-in-button và số phần tử đang hiển thị; chỉ tiếp tục HID khi có đúng một phần tử hiển thị.
- IMPLEMENTED: Log phân biệt selector không có trong DOM, phần tử có nhưng đang ẩn, và nhiều phần tử hiển thị.
- IMPLEMENTED: khi không khớp thẻ nhiệm vụ sau ba lần, Log kèm tối đa tám tiêu đề thẻ DOM nhìn thấy để xác định khác biệt thực tế.
- IMPLEMENTED: đổi thông báo foreground thành trạng thái ứng dụng TPIOS rời active, không kết luận riêng Lazada bị mất foreground.
- Bảo toàn HID Điểm danh, claim/OK, state machine, retry, recovery và điều kiện hoàn thành.
- Search/Game/Notification/Other chưa triển khai vì chưa có DOM và tín hiệu hoàn thành thực tế.
- Source commits: 599c2d2a18b278117c5af88efb973d481c23a401, e49064982a653b061e517d25b11dd51581739f01.
- Build/runtime NOT TESTED.

- Follow-up source commit e6a7c70876ac1bcbef418c732ceb2933e2c3d4e5: corrected the non-optional dictionary access in the guarded check-in diagnostic path; source re-fetch confirms the final access form.

- Follow-up source commit 4df7258c0647c02a2aa1f2b24d53a3268ceee99b: split the optional DOM-payload guard from the unique-visible-element guard so the diagnostic dictionary is only read after it is safely unwrapped.


## 2026-12-15 — CP-23: Root cause nhiệm vụ xem sản phẩm không tự chọn sản phẩm

- VERIFIED: “View any two deals” được phân loại product, nhưng sau khi mở trang nhiệm vụ, `.waitingForPage` chuyển thẳng sang `.scrolling`; `.scrolling` chỉ cuộn container chung rồi quay về danh sách.
- VERIFIED: chưa có code chọn product card, mở trang chi tiết, đếm lượt xem riêng từng sản phẩm, hoặc quay lại danh sách sản phẩm để chọn sản phẩm kế tiếp.
- `productCards` hiện chỉ thu thập đoạn text, chưa có href/identity/navigational evidence để tương tác an toàn.
- ROOT CAUSE: Product đang dùng generic timed-scroll, không phải product-view handler.
- BLOCKED: chưa có DOM/screen recording trang nhiệm vụ và trang chi tiết Lazada để xác minh selector, link và tín hiệu hoàn thành. Không đoán selector hoặc chạm tọa độ.
- Hướng triển khai sau khi có evidence: dedicated product-browse state machine, HID tap, xác minh trang chi tiết, chờ, Back, xác minh trở lại, chọn sản phẩm khác đến đủ số lượng; chỉ đếm lượt đã xác minh.
- Search + Product phải tách thành hai giai đoạn; Search hiện vẫn chưa có handler.
- Không thay đổi source trong checkpoint này; giữ nguyên claim, check-in, recovery, scroll và UI.
- Build/runtime NOT TESTED.


## 2026-12-21 — CP-24: Tiếp nhận video cào xu thủ công; audit handler toàn bộ

- GitHub issue comment `7909242818` contains a user-attachment URL for the manual Lazada coin workflow video. Link retained: https://github.com/Truongpink/Tpios/issues/1#issuecomment-7909242818.
- BLOCKED: attachment binary could not be retrieved by GitHub connector or web access. Video content has not been watched; do not describe its steps as verified.
- ECC Shin v1.0 re-read. Current source audit confirms Product/Video/Scroll share generic timed scrolling; no product selection/detail visit loop. Search/Game/Notification/Other lack dedicated handlers.
- Observer captures product card text only, not verified clickable links/product identity/detail state.
- Check-in unique-visible gate, mission action matching, claim selector/OK flow, progress/log, persistence and recovery exist in source but remain NOT DEVICE-VERIFIED.
- Source changes NONE. Next: user uploads MP4 directly into chat; inspect entire recording, write a step-by-step reference, then implement evidence-backed handlers.
- Build / Actions / install / runtime NOT TESTED.


## 2026-12-21 — CP-25: Video thủ công đã xem; chẩn đoán DOM nhiệm vụ được bổ sung

- Đã tải và xem video MP4 từ GitHub issue comment 7909242818 (6:02 phút). Quy trình chi tiết lưu tại `CAOXU_MANUAL_WORKFLOW.md`.
- Video xác nhận Product “View any two deals” = mở hai trang chi tiết sản phẩm khác nhau; Search = mở kết quả tìm kiếm theo từ khóa rồi xem N sản phẩm; Store = vào ba gian hàng khác nhau. Timed visit, game, Check-in, notification và claim được ghi riêng.
- Source: bổ sung `missionActions`, `imageLinks`, `productCandidates` vào DOM payload và log có giới hạn một lần/task/page. Chỉ chẩn đoán, chưa tự click card.
- BLOCKED: cần DOM href/class thật và dấu hiệu trang detail/store để viết auto-handler an toàn. Video không chứa dữ liệu DOM.
- Các phần ổn định giữ nguyên. Build / Actions / install / runtime NOT TESTED.


## 2026-12-22 — CP-26

- RESEARCHED: re-read ECC Shin Universal v1.0, current TPIOSCaoXu.swift, manual video workflow, and official Apple WKWebView navigation documentation.
- VERIFIED: Product still routes to generic timed scroll; Search and Store have no dedicated handler. Video defines the visible user journey and counts, but not DOM selectors/hrefs/accessibility identifiers.
- IMPLEMENTED: native return recovery now identifies the relevant Lazada WKWebView by validated mission-list URL / unique Back-capable Lazada WebView instead of requiring exactly one WebView total.
- Commit: 71844ca830e171614e5d568bf391327a112b8ce2.
- NOT TESTED: Swift compile, build, GitHub Actions, install, HID interaction, and live Lazada navigation.
- Remaining: dedicated Product, Search, Store handlers and separate evidence-backed handlers for other mission types.

## 2026-12-22 — CP-27: Manual DOM capture mode

- Source commits: 69c6c50bcfab2c89537e53ca8293a4d9c05981f6, 27a0cfdfd07e48f0dd6cee5ec4fcff3dfa453be3, cd1c2dfb6dd89b4e75333ea0b50bc97a632b5828, e6bcd6903539cd734be598844e4648f65f2d872e.
- IMPLEMENTED: nút Ghi DOM thủ công; lựa chọn 5 loại màn hình; nút capture theo yêu cầu; JSON event ID/session/timestamp; sao chép JSON và xóa snapshot.
- Capture mode dừng observer timer, khóa start automation và chặn appendLog thông thường; không có hành động HID/click/scroll/navigation.
- DOM snapshot có giới hạn, cấu trúc selector/ancestor/children, mission cards, interactive elements, product links, images, content nodes và search query được lọc.
- Privacy: URL bỏ query/hash; redact email/số điện thoại; không đọc cookie/storage/password/form values; không dump raw HTML/body text; tối đa 40 snapshot; không gửi dữ liệu ra ngoài.
- VERIFIED by source inspection: normal observer is not scheduled while capture mode is active; explicit button is the only entry to evaluate the DOM capture script.
- NOT TESTED: Swift compilation, build, Actions, installation, UI layout, WebKit capture and live Lazada data on iPhone.


## 2026-12-22 — CP-28: Chẩn đoán WebView discovery cho DOM thủ công

- VERIFIED: CP-27 lọc cứng URL host chứa `lazada` sau khi chỉ chọn một app root window; điều kiện này có thể loại WebView có host khác/URL nil. Hai event CP-27 chỉ chứng minh predicate cũ không tìm được ứng viên, không chứng minh giao diện native.
- VERIFIED: TPIOS tạo overlay window ở `.alert + 1`; DOM capture phải bỏ qua overlay và dò nội dung trong các foreground windows phía dưới.
- IMPLEMENTED: discovery quét nhiều foreground windows, không phụ thuộc host Lazada; chỉ chọn WebView có diện tích hiển thị lớn và duy nhất/dominant; trường hợp mơ hồ ghi chẩn đoán và không evaluate JavaScript.
- IMPLEMENTED: nếu không có WebView, snapshot lỗi kèm native view class/count summary; không thu text người dùng, nội dung trường nhập, cookie hoặc storage.
- Source commit: 3c4e1801189ef2ba0d9534b94309c16a9024063.
- NOT TESTED: Swift compile, build, GitHub Actions, install, WebKit capture và live search screen trên iPhone.
- Next: người dùng tự build; tại màn hình tìm kiếm chọn “Kết quả tìm kiếm” rồi bấm “Ghi nhận DOM màn hình này”; gửi JSON để xác nhận WebView/native và tiến hành selector audit.


## 2026-12-22 — CP-29 build failure diagnosis and repair

- VERIFIED: GitHub Actions Build TPIOS dylib run #309 (50929863307) failed in Compile Swift sources; Objective-C compile passed. Run #308 was cancelled.
- Exact Swift errors: type-check timeout in domCaptureRoots() at the connectedScenes/window chain; NSStringFromCGRect is unavailable in current Swift. Existing unrelated deprecation/unused-value warnings were not build blockers.
- IMPLEMENTED: source commit 71b97a42d45ae080b4e56a72a654e919342e4b65. Scene/window enumeration is now split into typed steps; CGRect formatting uses NSCoder.string(for:); two unused counters removed.
- Workflow audit: .github/workflows/build.yml stages are correctly gated by shell failure; package/upload were skipped because Swift compilation failed. .github/workflows/backup-release.yml correctly gates releases on a successful build and was not itself the root cause. Workflow files unchanged.
- NOT TESTED: post-fix build, dylib artifact, backup release, install/device runtime. No Actions run was triggered by this repair.

- Follow-up cleanup commit: 82ba542ba6c0fc7446ff94cdcd2338b353c479f7 removes the two unused local counters that remained in the Lazada observer after the first repair. This is warning cleanup only; no automation behavior changed.


## 2026-12-22 — CP-30: Native hierarchy capture

- Added manual UIKit hierarchy capture as fallback for a screen with no visible WKWebView.
- Preserved the existing WebKit DOM path and safe refusal for ambiguous WebViews.
- Native selection uses the largest eligible foreground content window and refuses near-equal competing windows.
- Snapshot bounded to 180 nodes / 8 levels; avoids text-field and search-bar entered values; redacts email/phone in captured labels.
- NOT TESTED: compile/build/Actions/install/runtime. Await user-generated native capture JSON before interpreting product cells or implementing product automation.


## 2026-12-22 — CP-31: Fix Swift compile errors from run #315

- VERIFIED: Build TPIOS dylib run #315 / ID `50973629889`, job `157364770291`, failed only in Swift compile. Fatal diagnostics: `NSStringFromCGSize` and `NSStringFromCGPoint` unavailable in current Swift; Objective-C compile succeeded.
- IMPLEMENTED: changed scroll content size/offset serialization to numeric strings; removed two unused local variables reported as warnings.
- Audited `.github/workflows/build.yml` and `.github/workflows/backup-release.yml`; no workflow configuration defect found, so both remain unchanged.
- NOT TESTED: post-fix compile/build, artifact, backup release, install or iPhone runtime. No Actions run was started by this repair.


## 2026-12-22 — CP-32: Investigate slow macOS runner allocation

- VERIFIED: build workflow has one `macos-latest` job and no concurrency group/matrix fan-out. YAML unchanged.
- Run #316 (`50974201846`) spent 13m51s between creation and cancellation; #317 (`50976255968`) was queued at the latest API snapshot. Prior runs #313/#307 completed in 5m52s/39s respectively (end-to-end, not isolated queue durations).
- GitHub staff publicly confirmed macOS capacity peaks are causing longer queues/cancellations; official docs explicitly acknowledge longer macOS startup during high demand. Public status page was green for Actions on Dec 22, but individual runner-label capacity is not shown.
- Conclusion: GitHub-hosted macOS capacity pressure is the best-supported cause; no evidence of a TPIOS workflow defect. No source/workflow changes; no Actions run was started by this investigation.
- NOT TESTED: whether run #317 later acquired a runner after the API snapshot; account-wide concurrent usage was not fully visible.


## 2026-12-22 — CP-33: Giảm dữ liệu DOM capture

- IMPLEMENTED: thay native hierarchy dump bằng danh sách phẳng tối đa 32 label/button/accessibility/placeholder có nội dung, có class tùy biến để nhận diện thành phần.
- IMPLEMENTED: loại bỏ discovery/window summaries khỏi JSON; loại bỏ frame/alpha/depth/scroll geometry, generic wrapper nodes, child hierarchy và metadata trùng lặp.
- IMPLEMENTED: WebView payload phân nhóm theo screen type, giới hạn số lượng; bỏ images/counts/search input value và nested child descriptions.
- PRIVACY: không đọc UITextField.text, UISearchBar.text hoặc input.value; URL query/hash bị loại; email/điện thoại được che.
- Source commit: 09d793c1c967c28080bb377480eee6f5008bfc61.
- NOT TESTED: Swift compile/build, Actions, install và iPhone runtime. User chạy workflow thủ công.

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


## CP-35 — Touch Recorder feasibility (2026-12-22)

- **VERIFIED:** Current main tree at `18c9b0e532491902c4d3909547a9254879bbfd3c`; ECC Shin Universal v1.0 read.
- **VERIFIED:** TPIOS is an injected dylib initialized inside the host process (`TPIOSBootstrap.m`, `TPIOSEntry.swift`, `ARCHITECTURE.md`).
- **VERIFIED:** `CHMTouchBackend` supports synthetic DOWN/UP dispatch only; no physical touch recording path exists.
- **VERIFIED:** `TPIOSCaoXu.swift` records WebView DOM click details (`manualTargetTaps`), not UIKit physical touch sequences.
- **VERIFIED:** Build workflow compiles all `*.swift` files.
- **DECISION:** B — CONDITIONAL. An in-process `UIApplication.sendEvent` observer is the appropriate candidate for physical UITouch capture. Must filter overlay events and suppress TPIOS-generated HID events. Object identity is limited to information UIKit directly exposes; WebView DOM targets are not guaranteed.
- **NOT IMPLEMENTED:** No source changes in CP-35 research checkpoint.
- **NOT TESTED:** No build, runtime hook, physical recording, export, or replay was run. User retains control of GitHub Actions/build.
- **NEXT:** Implement minimal explicit Start/Stop recording and one-record export; verify on device before multi-step replay. Current backend lacks MOVE phase, so swipe replay is deferred.


## 2026-12-22 — CP-36: Touch Recorder safety gate

- Đã đọc ECC Shin Universal v1.0 và kiểm tra source hiện tại trên `main`.
- VERIFIED: backend chạm giả lập tạo `UITouch`/`UIEvent`, gọi `UIApplication.sendEvent`, sau đó enqueue/dispatch HID; overlay nằm trong `TPIOSPassThroughWindow`.
- Phân tích rủi ro: recorder chạm thật trên app cần quan sát event pipeline dùng chung. Chưa chứng minh được cách hook không ảnh hưởng đường event của Cào xu hoặc không nhận nhầm event tổng hợp.
- Quyết định theo yêu cầu bảo vệ chức năng ổn định: dừng trước khi sửa source. Không thêm hook/swizzle, không thay đổi bất kỳ file code nào.
- Source implementation: NONE. Build/Actions/device: NOT RUN.
- Status: RESEARCHED / BLOCKED FOR SAFE IMPLEMENTATION; NOT IMPLEMENTED; NOT RUNTIME VERIFIED.


## 2026-12-22 — CP-37: Đánh giá tái sử dụng CHMTouchBackend

- Đã đọc lại ECC Shin Universal v1.0 và kiểm tra source `main`.
- VERIFIED: `CHMTouchBackend` chỉ phát chạm giả lập DOWN/UP; `TPIOSAutoClickEngine` chỉ gọi backend để phát chạm, không ghi nhận ngón tay thật.
- VERIFIED: `manualTargetTaps` trong `TPIOSCaoXu.swift` là click listener của WebView DOM, không phải bộ ghi chạm vật lý UIKit.
- VERIFIED: repo đã có nhiều method-swizzling hook ở các thành phần khác. Chưa có `UIApplication.sendEvent` recorder; thêm hook toàn cục khi chưa chứng minh được lọc HID giả và chuyển tiếp event an toàn có nguy cơ hồi quy.
- Kết luận: có thể tái sử dụng `CHMTouchBackend` làm đầu ra phát lại cho các bản ghi DOWN/UP sau này, nhưng backend không thể tự tạo đầu vào ghi chạm tay. Chưa có đường thu chạm thật đủ an toàn để triển khai Start/Stop.
- Quyết định: dừng trước khi sửa source; không thay đổi backend, bootstrap, controller, WebView, Cào xu hoặc menu.
- Source changes: NONE. Build/Actions/release/install/device: NOT RUN.
- Trạng thái: RESEARCHED; Touch Recorder NOT IMPLEMENTED; replay reuse CONDITIONAL; runtime NOT TESTED.


## 2026-12-22 — CP-39 DOM recorder simplification

- VERIFIED: giao diện cũ dùng `UISegmentedControl` với 5 loại màn hình; JavaScript dump thêm heading/action/content tổng quát không giới hạn đúng theo nhiệm vụ.
- IMPLEMENTED: thay bộ chọn 5 loại bằng một nhãn và một nút ghi DOM; tự phân loại màn hình; chỉ xuất dữ liệu theo nhóm tương ứng và giới hạn số phần tử. Không nhận diện chắc chắn thì ghi lỗi ngắn, không dump đại trà.
- Native fallback giảm từ 32 xuống tối đa 10 phần tử. Không đọc giá trị input/search; giữ URL đã làm sạch và che email/điện thoại.
- Source commits: `1b0fb39fa0807b0e90427ebc8f52924b0d589d08`, `c87f10b0c4b220cd1182dd6c4cf8e4a43eaeeebd`.
- Touch Backend và automation handlers không đổi. Swift build, GitHub Actions, cài đặt và kiểm tra Lazada thực tế: NOT TESTED.


## 2026-12-22 — CP-40: Phân loại danh sách gian hàng và nhận diện màn hình native

- VERIFIED: DOM-001 có anchor class `storeCard_15afc178` và URL `/shop/...`; đây là danh sách gian hàng, không phải danh sách sản phẩm.
- IMPLEMENTED: ưu tiên nhận diện `storeCard_*` / đường dẫn `/shop/` thành `Danh sách gian hàng`, xuất riêng `store_items` (tối đa 5). Không dùng riêng sự hiện diện của ảnh để kết luận là sản phẩm; product links cần class/URL/query evidence rõ hơn và loại trừ shop links.
- IMPLEMENTED: native capture nhận diện `LAAIOSSearchBar` + placeholder thành `Thanh tìm kiếm native`; dấu hiệu Back được dùng làm tiêu đề ngữ cảnh, không kết luận đây là trang kết quả tìm kiếm. Nhận diện `LALazmallHeaderView` + `Thương Hiệu` thành `Trang thương hiệu LazMall (native)`.
- IMPLEMENTED: payload DOM chuẩn hóa theo `screen_type`, `page_title`, `mission_items`, `product_items`, `store_items`, `search_fields`, `detail_actions`; các mảng rỗng được bỏ qua. Native output chỉ giữ trường nhận diện có ích, không dump lại danh sách UIKit thô.
- Bảo toàn: một nút ghi DOM; native cap vẫn tối đa 10 phần tử / 160 view duyệt; không đọc giá trị nhập search; không sửa Touch Backend, touch/swipe, observer hay automation handlers.
- Source commits: `b26ac96b1c8c463080ba8234154db2a3e90c5e94`, `dd163f5ff24da4009cf7570dfe1ff5a43f77c0b9`, `e2b4908ab3e6c7d9e11a43d8052520e16638f43b`, `d2eb40659c81de1a5a4015d564ef6e7380a530c1`.
- Source-level checks: store/product predicates separated; broad image-only product heuristic removed; native labels and compact payload present; five-tab selector remains absent.
- Swift compile, GitHub Actions, installation and live Lazada capture on iPhone: NOT TESTED. No workflow was run.

- Follow-up source commit: `f486b061ececdd774f32797169e75376c90f2866` — corrected the store-page condition and re-fetched `main`; source-level check confirms the condition is syntactically clean.

## CP-42 — Ghi toàn bộ nhiệm vụ đã tải trong một bản ghi DOM (2026-12-22)

- VERIFIED từ ba ảnh issue comment #7942549291: danh sách hiển thị 10 nhiệm vụ, được trải trên ba ảnh cuộn của cửa sổ “Nhiệm vụ hôm nay”.
- VERIFIED từ source trước sửa: DOM capture chỉ lấy tối đa 8 `.mission-item-center` đang nằm trong viewport; do đó có thể bỏ sót thẻ ngoài vùng nhìn thấy.
- IMPLEMENTED: một lần bấm capture danh sách nhiệm vụ nay truy vấn toàn bộ `.mission-item-center` đã render trong DOM (không yêu cầu đang nằm trong viewport), lọc wrapper lồng, và ghi tối đa 40 thẻ trong cùng một event. Payload thêm `source_url`, `mission_count` và `mission_items_truncated`; từng thẻ giữ text/selector và tối đa 4 control thực tế.
- IMPLEMENTED: control ghi `href` đã làm sạch nếu chính nó hoặc ancestor anchor có liên kết. `destination_status` phân biệt `href_available_navigation_not_verified` và `requires_user_click_observation`. Không tự bấm nhiệm vụ, không suy đoán đích của handler JavaScript/native.
- LIMIT: đây là toàn bộ thẻ đã có trong DOM tại thời điểm capture. Không tự cuộn trang, không kích hoạt lazy-load; nếu Lazada chỉ tạo thẻ khi cuộn thì cần capture khác sau khi chúng được tải. Đích thực tế của điều hướng SPA/JavaScript/native chưa được xác minh chỉ từ href.
- BẢO TOÀN: không sửa touch backend, automation, scroll, claim, observer, giao diện hay workflow. Một bản ghi tổng hợp vẫn là một event DOM.
- NOT TESTED: Swift compile, Actions, cài đặt, runtime iPhone và đối chiếu JSON DOM thực tế. Người dùng tự chạy workflow; không có Actions nào được dispatch.


## 2026-12-22 — CP-43: Lấy control trong wrapper nhiệm vụ LazCoins

- USER-REPORTED: DOM-001 ghi nhận 14 .mission-item-center, nhưng cả 14 controls[] đều rỗng; đường dẫn node cho thấy mỗi card nằm trong li.mission-item-wrapper.
- VERIFIED trước sửa: DOM capture chỉ truy vấn các control bên trong chính .mission-item-center; vì vậy control nằm ngoài node card không thể được tìm thấy.
- IMPLEMENTED: truy vấn control trong li.mission-item-wrapper tương ứng; fallback leo tối đa 3 ancestor nhưng dừng nếu wrapper chứa hơn một mission card. Không lấy control từ nhiệm vụ khác.
- IMPLEMENTED: payload từng nhiệm vụ thêm wrapper info, tối đa 8 direct-child summaries, control_status, mission_name, control_type (execute/claim/interactive), selector, onclick_present, data-* giới hạn 8 thuộc tính và thông tin href/destination. Tối đa 4 control mỗi nhiệm vụ.
- DESTINATION SAFETY: href chỉ được ghi là href_available_navigation_not_verified; handler JS/delegated hoặc control không có href tiếp tục yêu cầu quan sát click thủ công. Không tự click, không gán URL đích giả.
- BẢO TOÀN: không sửa Touch Backend, HID, automation, observer, scroll, claim flow, giao diện hoặc workflow. Không thay đổi giới hạn 40 nhiệm vụ và một event capture.
- NOT TESTED: Swift compile, GitHub Actions, cài đặt và DOM runtime trên iPhone. Chưa có bằng chứng thực tế xác nhận các nút nào sẽ xuất hiện trong capture mới.
- NEXT: người dùng tự chạy workflow, cài bản mới, mở danh sách nhiệm vụ và bấm capture một lần; gửi JSON để đối chiếu control và href.


## CP-44 — Nhận diện trang gian hàng từ header thực tế

- VERIFIED: comment 7943641177 là ảnh chụp trang Elmich Vietnam; giao diện thể hiện ô “Tìm trong cửa hàng”, nhãn “Gian hàng chính hãng”, nút “Theo Dõi” và thông tin “Cửa hàng 5 năm”.
- VERIFIED: classifier cũ chỉ nhận diện trang gian hàng bằng pathname /shop/ hoặc các class shop/seller/store-name. Khi trang dùng route khác và class header không khớp, màn hình rơi vào “Chưa nhận diện”.
- IMPLEMENTED: thêm fallback có điều kiện chặt: phải có ô tìm kiếm với placeholder “Tìm trong cửa hàng” và ít nhất 2/3 tín hiệu header (Gian hàng chính hãng, Theo Dõi, Cửa hàng N năm). Không dùng riêng chữ “Theo dõi” để phân loại.
- IMPLEMENTED: khi nhận diện trang gian hàng, payload chỉ thêm store_page.url và recognition_evidence; không dump body text, không thu thập danh sách sản phẩm hoặc controls toàn trang.
- BẢO TOÀN: không thay đổi Touch Backend, thao tác chạm, cuộn, điều hướng, automation, claim flow, giới hạn capture hoặc workflow.
- NOT TESTED: Swift compile, GitHub Actions, cài đặt và runtime iPhone. Ảnh chứng minh giao diện, nhưng không cung cấp DOM/URL runtime của trang Elmich.
- NEXT: người dùng tự chạy workflow và capture lại trang Elmich; xác nhận screen_type=Gian hàng và store_page xuất hiện.


## CP-45 — Sửa lỗi Swift compile do regex escape trong JS string

- VERIFIED: GitHub Actions run #324 (51028018210), step Compile Swift sources, thất bại tại TPIOSCaoXu.swift:3103 với 3 diagnostics `invalid escape sequence in literal` trên `\s`, `\d`, `\s`.
- ROOT CAUSE: regex JavaScript nằm trong Swift multiline string; backslash của regex chưa được escape theo cú pháp Swift.
- FIX: escape backslash ở source Swift để nội dung JavaScript runtime vẫn nhận `\s+\d+\s*` như regex dự định. Không thay đổi điều kiện nhận diện trang gian hàng.
- NOT TESTED: chưa chạy lại Actions theo quy tắc dự án; compile success chưa được xác nhận sau sửa.


## CP-46 — Chẩn đoán có giới hạn cho màn hình Lazada chưa phân loại (2026-12-22)

- Triệu chứng USER-REPORTED: DOM-001 trả về `capture_error` “Không nhận diện chắc chắn loại màn hình Lazada”; không có page metadata hoặc mission data.
- Root cause: CHƯA ĐỦ BẰNG CHỨNG để kết luận vì payload cũ chỉ trả một chuỗi lỗi khi mọi classifier đều không khớp; nó không ghi lại tín hiệu cấu trúc đã kiểm tra. Không được gán nguyên nhân là selector Lazada thay đổi hoặc WebKit lỗi khi chưa có dữ liệu.
- IMPLEMENTED: nhánh “Chưa nhận diện” nay trả diagnostic giới hạn gồm URL đã bỏ query/hash, title giới hạn, readyState, viewport, số lượng phần tử theo các selector hiện có, các tín hiệu gian hàng dạng boolean và tối đa 6 phần tử con cấp cao nhất (tag/class/id đã giới hạn độ dài). Không trả body text, HTML, giá trị input, từ khóa tìm kiếm, cookie, storage hay dữ liệu cá nhân.
- IMPLEMENTED: Swift đính kèm object diagnostic vào cùng event capture_error thay vì loại bỏ nó.
- Không tự nới classifier, không tự click/scroll/claim; các màn hình chưa xác định vẫn fail closed.
- Source commit: 5598669ba44c8ebdeeddc6ca8f998369dc2006c1.
- Nghiên cứu: Apple WKWebView evaluateJavaScript completion handler xác nhận callback phân biệt kết quả và lỗi thực thi; MDN getBoundingClientRect mô tả kích thước/vị trí viewport. Các nguồn này hỗ trợ phân biệt tầng thực thi với tầng DOM nhưng không xác nhận cấu trúc Lazada hiện tại.
- NOT TESTED: Swift compile, Actions, cài đặt và iPhone runtime. Cần một capture mới trên đúng màn hình lỗi để kết luận classifier signal nào thiếu.
- Actions không được chạy; người dùng tự chạy workflow.


## CP-47 — Ghi cấu trúc WebView theo tab, không yêu cầu phân loại trước (2026-12-22)

- USER-REQUESTED: thay cách “classifier phải đoán đúng screen type rồi mới capture” bằng ghi nhận cấu trúc tab hiện tại trước, sau đó mới truy vết các nhiệm vụ.
- VERIFIED SOURCE: capture hiện chọn một WKWebView từ các ứng viên theo diện tích hiển thị; script cũ trả `capture_error` khi tất cả screen classifier không khớp. Nhiệm vụ hiện được nhận diện qua `.mission-item-center` và controls liên quan trong wrapper.
- IMPLEMENTED: bỏ việc từ chối snapshot chỉ vì `screenType === 'Chưa nhận diện'`. Màn hình không khớp classifier vẫn trả `screen_type: 'Tab Web (chưa phân loại)'` cùng snapshot cấu trúc giới hạn.
- IMPLEMENTED: mọi WebView snapshot (cả recognized và unclassified) có `source_url` đã bỏ query/hash, `ready_state`, `structure_summary` (document root, tối đa 12 body children, số lượng node/anchor/button/form/mission) và tối đa 60 `interactive_elements` với selector path giới hạn, nhãn giới hạn, href sạch và interaction evidence.
- IMPLEMENTED: thêm tối đa 40 `mission_candidates`; mỗi candidate ghi title giới hạn, path, wrapper path và tối đa 4 controls kèm href/event-handler evidence. Interactive elements có mission_context khi nằm trong mission card.
- PRIVACY: không đọc input.value, nội dung form nhập, cookie, local/session storage, token hoặc auth; lọc data-* có tên nhạy cảm; không dump HTML/body text; URL bỏ query/hash; text được giới hạn và che email/điện thoại theo helper hiện có.
- NOT IMPLEMENTED: chưa có tính năng so sánh before/after tự động, theo dõi event listener runtime, MutationObserver liên tục hoặc ghi thao tác chạm vật lý. Các snapshot thủ công nhiều lần vẫn là các event độc lập, chưa có diff engine. Không tuyên bố truy vết handler JS nội bộ nếu không có href/DOM evidence.
- WEBKIT RESEARCH: Apple WKWebView evaluateJavaScript mô tả thực thi JS và kết quả/lỗi; WKUserContentController/WKScriptMessageHandler mô tả bridge JS-native. MDN MutationObserver mô tả quan sát thay đổi DOM theo subtree/options và disconnect; chưa bật observer trong CP-47 vì có thể tạo dữ liệu thừa và chưa cần cho snapshot thủ công.
- SOURCE commits: 3ad2a764cea9ef5ea1a736227f62e22c80fc9b4f, e189914be23498023679d18b75acf2c9560215d7.
- NOT TESTED: Swift compile, Actions, cài đặt, WKWebView runtime và dữ liệu thực tế trên iPhone. Không chạy workflow.
