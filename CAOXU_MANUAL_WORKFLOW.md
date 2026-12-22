# Quy trình cào xu Lazada thủ công — trích xuất từ video GitHub

**Nguồn chính:** [Issue #1, comment 7909242818](https://github.com/Truongpink/Tpios/issues/1#issuecomment-7909242818)  
**Video:** tệp MP4 đính kèm trong comment, đã tải bằng GitHub user-content tool và xem trực tiếp.  
**Thời lượng:** 362,1 giây (6 phút 2 giây), 10 fps, 464 × 848.  
**Phạm vi:** ghi lại những gì nhìn thấy trên màn hình; không suy diễn DOM selector hoặc URL nội bộ.

## Quy trình quan sát được

### 1. Vào trang Xu và mở Nhiệm vụ hôm nay
- Mở Lazada, vào trang Xu/LazCoins.
- Danh sách Nhiệm vụ hôm nay hiển thị các thẻ nhiệm vụ, tiến độ dạng `0/n`, mức Xu và nút hành động `Thực hiện` hoặc `Tìm kiếm`.
- Có nhiều nhiệm vụ khác loại; phải xử lý theo đúng loại, không dùng một thao tác cuộn chung cho tất cả.

### 2. Nhiệm vụ xem sản phẩm — “Tìm sản phẩm bạn đang rất muốn mua! / View any two deals”
- Tại khoảng 40 giây, thẻ hiển thị tiến độ `0/2`, thưởng 800 Xu.
- Chạm `Thực hiện` mở trang danh sách sản phẩm có tiêu đề “Coins Mission JFY”.
- Chọn một sản phẩm trong danh sách để mở trang chi tiết sản phẩm.
- Trở lại danh sách sản phẩm, chọn một sản phẩm khác.
- Video thể hiện bong bóng tiến độ `Xem 1 sản phẩm`, sau đó `Xem 2 sản phẩm`; sau lượt thứ hai Lazada hiển thị thông báo hoàn thành nhiệm vụ và nút `Nhận`.
- Kết luận quan sát: nhiệm vụ yêu cầu các lượt xem trang chi tiết sản phẩm, không phải chỉ mở danh sách hoặc cuộn trang. Mỗi lượt phải là một sản phẩm khác nhau và phải xác nhận đã vào trang chi tiết.

### 3. Nhiệm vụ tìm kiếm + xem sản phẩm — ví dụ “Tìm 'cáp sạc type c' & Xem 3 sản phẩm”
- Thẻ nhiệm vụ hiển thị từ khóa tìm kiếm và số sản phẩm cần xem; nút hành động là `Tìm kiếm`.
- Chạm `Tìm kiếm` mở trang kết quả tìm kiếm với từ khóa nhiệm vụ đã được điền sẵn.
- Từ trang kết quả, mở trang chi tiết các sản phẩm; quay lại kết quả để chọn sản phẩm tiếp theo.
- Video thể hiện ba lượt sản phẩm khác nhau và ở cuối video thẻ nhiệm vụ hiển thị `3/3`.
- Một nhiệm vụ tìm kiếm khác với từ khóa “ăn vặt” và yêu cầu xem 2 sản phẩm cũng xuất hiện trong danh sách; video cho thấy trang kết quả của từ khóa đó.
- Kết luận quan sát: tìm kiếm và xem sản phẩm là hai giai đoạn nối tiếp. Không được đánh dấu hoàn thành chỉ vì trang kết quả tìm kiếm đã mở.

### 4. Nhiệm vụ xem gian hàng — “Xem 3 gian hàng giảm Xu xịn”
- Chạm `Thực hiện` mở trang thương hiệu “LazCoins x Brands”.
- Chọn các thương hiệu/gian hàng khác nhau để mở trang cửa hàng.
- Video hiển thị các cửa hàng như ATH Lighting Store và Elmich Vietnam; sau khi đủ ba lượt, thẻ nhiệm vụ hiển thị `3/3` và nút `Nhận`.
- Kết luận quan sát: đây là nhiệm vụ ghé thăm nhiều gian hàng khác nhau, không phải cuộn một trang sản phẩm bất kỳ.

### 5. Nhiệm vụ ghé thăm theo thời lượng
Video có các nhiệm vụ riêng:
- “Lượt trang LazAffiliates trong 15 giây” — mở trang LazAffiliates; màn hình có bộ đếm lượt xem.
- “Lượt xem sản phẩm mới trong 10 giây” — mở trang “New Assortment”; bộ đếm 400 Xu hiển thị trên trang.
- “Xem trang mua sắm LazMall” — mở trang LazMall với danh sách sản phẩm.
- “Lướt trang Siêu Tiết Kiệm” — xuất hiện trong danh sách nhiệm vụ.
- Những nhiệm vụ này cần xác minh đúng trang đích và đủ thời lượng; không được coi một trang bất kỳ là hợp lệ chỉ vì URL đã đổi.

### 6. Nhiệm vụ trò chơi
- Video hiển thị “Chơi Merge Boss trong 10s” và “Chơi GogoMatch ngay!”.
- Merge Boss mở màn hình trò chơi riêng; video cho thấy màn hình bàn chơi, trạng thái trò chơi và màn hình phần thưởng.
- Không suy ra rằng chỉ mở game là đủ; điều kiện hoàn thành phải được xác nhận từ trạng thái nhiệm vụ Lazada sau khi quay lại.
- Không tự động chạm các ô trò chơi theo tọa độ cố định khi chưa có bằng chứng về luật chơi và trạng thái bàn.

### 7. Nhiệm vụ điểm danh / thông báo
- “Xem Thử Thách Đăng Nhập!” mở trang “Thử Thách Check-in”.
- Trang có nút `Check-in ngay`; sau thao tác, video hiển thị màn hình chúc mừng/phần thưởng.
- “Nhận Thông Báo Điểm Danh Hằng Ngày” là một thẻ nhiệm vụ riêng. Không được tự cấp quyền thông báo hệ thống nếu chưa có xác nhận rõ ràng từ người dùng.

### 8. Nhận thưởng
- Khi Lazada xác nhận nhiệm vụ hoàn thành, thẻ nhiệm vụ đổi sang trạng thái có nút `Nhận`.
- Chạm `Nhận` có thể xuất hiện hộp thoại chúc mừng và nút `OK`.
- Chỉ đánh dấu hoàn thành sau khi giao diện Lazada xác nhận đã nhận thưởng/trạng thái nhiệm vụ đã đổi; không suy ra từ việc đã chạm nút.

## Đối chiếu với source hiện tại

### VERIFIED — thiếu handler
- `missionKind` phân loại product/search/game/notification/video/scroll/other, nhưng chưa có loại store riêng.
- `supportsTimedVisitHandler` chỉ cho phép scroll/product/video.
- Product hiện đi vào generic timed-scroll; không có vòng lặp chọn N sản phẩm, xác minh trang chi tiết, quay lại danh sách và đếm sản phẩm khác nhau.
- Search hiện bị từ chối do chưa có handler; không có giai đoạn search → results → product detail visits.
- Store task “Xem 3 gian hàng giảm Xu xịn” không có handler riêng.
- Game/notification/widget/DailyRewards và một số nhiệm vụ khác chưa có handler riêng.
- Trước CP-25 observer tạo `missionActions` và `productCards` nhưng không trả `missionActions` ra payload; `productCards` chỉ là text snippets. CP-25 đã trả `missionActions` và bổ sung `imageLinks`/`productCandidates` (href, text, class, số ảnh, kích thước) để chẩn đoán. Dữ liệu này hiện chỉ ghi log chẩn đoán, chưa được dùng để tự chạm.

### VERIFIED — phần đã có và cần bảo vệ
- Mission card selector `.mission-item-center`, các action `.mission-item-btn-go` / `.mission-item-btn-claim`.
- Quét claim độc lập, xác minh hộp thoại OK, check-in unique-visible gate, popup recovery.
- Timeout/recovery, persistence và UI Tiến trình/Log.
- Đây là bằng chứng source-level, không phải xác nhận runtime.

## Giới hạn bằng chứng
- Video cung cấp chuỗi thao tác màn hình và tiến độ nhiệm vụ, nhưng không chứa DOM tree, href, selector, accessibility identifiers hoặc API response.
- Vì vậy chưa thể khẳng định selector sản phẩm/gian hàng cụ thể hoặc điều kiện DOM chính xác của trang chi tiết.
- Không được tự đặt selector, URL, tọa độ hoặc thời lượng chờ ngoài dữ liệu nhìn thấy. Bước kỹ thuật tiếp theo là bổ sung chẩn đoán DOM có giới hạn để lấy href/class/tiêu đề của các card hiển thị trong chính WebView, sau đó mới triển khai click tự động.

## Mốc thời gian tham khảo
- 00:40–00:50: danh sách nhiệm vụ Product, Search, Store và các nhiệm vụ khác.
- 00:55–01:10: Coins Mission JFY, mở sản phẩm, tiến độ 1/2 → 2/2 và hoàn thành nhiệm vụ.
- 01:15–01:25: LazCoins x Brands và mở các gian hàng.
- 01:20–01:45: các nhiệm vụ tìm kiếm; kết quả từ khóa “ăn vặt”.
- 02:50–03:05: Merge Boss và Thử Thách Check-in.
- 03:10–03:35: LazAffiliates, trang New Assortment và nhiệm vụ ghé thăm theo thời lượng.
- 06:00: hai nhiệm vụ sản phẩm hiển thị hoàn thành 2/2 và 3/3.


## Rà soát triển khai CP-26 — 2026-12-22

- Video tiếp tục là đặc tả hành vi: Product = mở hai sản phẩm khác nhau; Search = mở kết quả từ khóa rồi xem N sản phẩm; Store = mở ba gian hàng khác nhau. Các bước này không được thay bằng generic scroll.
- Đối chiếu source TPIOSCaoXu.swift: .waitingForPage hiện chuyển mọi Product/Video/Scroll sang .scrolling; .scrolling chỉ thay đổi scrollTop. Vì vậy Product chưa thực hiện đúng video. Search và Store vẫn không có handler. Đây là lỗi logic source đã xác nhận, không phải giả thuyết từ log.
- Tài liệu video không cung cấp DOM/href hoặc cấu trúc accessibility của từng thẻ sản phẩm/gian hàng. Không thêm selector cụ thể hay thao tác tự động dựa trên suy đoán.
- CP-26 sửa một lỗi độc lập đã thấy trong source: native return recovery trước đây yêu cầu tổng số WKWebView đúng bằng 1. Nay ưu tiên WebView Lazada có URL trùng danh sách đã xác nhận, tiếp đến WebView Lazada duy nhất có lịch sử Back, rồi mới dùng ứng viên Lazada duy nhất. Nếu vẫn mơ hồ, bỏ qua an toàn.
- Tài liệu kỹ thuật Apple: https://developer.apple.com/documentation/webkit/wkwebview và https://developer.apple.com/documentation/webkit/wkwebview/goback%28%29.
- Product/Search/Store handlers chưa được triển khai trong CP-26; không tuyên bố toàn bộ nhiệm vụ đã được fix.

## CP-27 — Quy trình ghi DOM thủ công trên iPhone

Mục tiêu: lấy DOM thật từ đúng màn hình Lazada do người dùng tự mở, thay vì suy luận selector từ log automation.

1. Mở panel Cào Xu và bấm **Ghi DOM thủ công**. Chế độ này dừng observer timer và tắt automation cho đến khi kết thúc phiên.
2. Tự thao tác trong Lazada: mở danh sách nhiệm vụ, trang kết quả, sản phẩm hoặc gian hàng. Có thể thu gọn panel để thao tác rồi mở lại.
3. Chọn đúng nhãn sự kiện trên thanh phân loại: Danh sách nhiệm vụ / Danh sách sản phẩm / Chi tiết sản phẩm / Kết quả tìm kiếm / Gian hàng.
4. Bấm **Ghi nhận DOM màn hình này** sau khi trang đã hiển thị ổn định. Mỗi lần bấm tạo một event có ID, timestamp, session ID và nhãn sự kiện.
5. Lặp lại sau từng thao tác thủ công cần ghi lại. Không có polling, không tự click, không tự cuộn, không tự điều hướng và không tự claim.
6. Bấm **Sao chép JSON** để lấy toàn bộ dữ liệu phiên. Có thể sao chép sau khi kết thúc chế độ ghi DOM; dữ liệu vẫn được giữ trong bộ nhớ cho đến khi xóa, bắt đầu phiên mới hoặc đóng app. **Xóa dữ liệu** chỉ xóa snapshot DOM hiện tại.

Payload có URL dạng origin + path (bỏ query/hash), page title, headings, mission cards, các link/button tương tác, product links, ảnh, các node có dấu hiệu title/price/SKU/rating/review/sold, cấu trúc ancestor/child có giới hạn và search query khi trường tìm kiếm được nhận diện rõ.

Bảo vệ dữ liệu: không đọc cookie, localStorage, sessionStorage, mật khẩu hoặc giá trị form thông thường; search query bị giới hạn độ dài và loại bỏ nếu giống email/số điện thoại; text có email/số điện thoại được che; không lưu toàn bộ HTML hoặc toàn bộ body text. Snapshot giới hạn 40 event; dữ liệu chỉ nằm trong bộ nhớ phiên của app, không upload server. Nếu có nhiều WKWebView Lazada cùng phù hợp, capture ghi lỗi mơ hồ thay vì chọn ngẫu nhiên.

Giới hạn: nhãn sự kiện do người dùng chọn, không phải hệ thống tự xác định page type. DOM snapshot là dữ liệu tại thời điểm bấm; thao tác thủ công giữa hai snapshot không tự được ghi lại.


## CP-29 — Build repair note (2026-12-22)

The CP-28 DOM discovery implementation initially failed the Swift compile stage in Actions run #309. The two blocking errors were a complex connectedScenes/window expression that exceeded the compiler's type-checking budget and use of NSStringFromCGRect. Both were corrected in source commit 71b97a42d45ae080b4e56a72a654e919342e4b65 by splitting scene/window enumeration into typed steps and using NSCoder.string(for:). This note does not change the observed manual Lazada workflow or establish build/runtime success.


## CP-30 — Ghi cây giao diện native bằng tay

Khi chọn một loại màn hình và bấm `Ghi nhận DOM màn hình này`, nếu không có WKWebView hiển thị, tool sẽ thử ghi cây UIKit native. Chọn cửa sổ nội dung foreground lớn nhất ở window level không cao hơn `.normal`; nếu có cửa sổ khác có diện tích gần tương đương (chênh dưới 10%) thì từ chối ghi để tránh lấy nhầm. JSON có `capture_mode: native_uikit_view_hierarchy`, `root_controller`, `window_class`, `discovery` và `native_view_hierarchy.hierarchy`. Cây giới hạn 180 node / 8 cấp; ghi class, frame, visible frame, UILabel/button/accessibility text đã che email/điện thoại, placeholder và hình học scroll. Không đọc nội dung đang nhập trong UITextField/UISearchBar. Không tự chạm, cuộn, điều hướng hoặc nhận xu. `DXScrollerLayoutCell`/`LASearchBaseDxCell` chỉ là tên class quan sát được; chưa được coi là product card cho đến khi hierarchy và nội dung thực tế chứng minh.


## CP-33 — DOM capture tối thiểu (2026-12-22)

DOM capture được giới hạn theo màn hình người dùng chọn. Native UIKit chỉ xuất tối đa 32 text/control records dạng phẳng (kind, text, class tùy biến và container class khi có, enabled cho button); không xuất cây hierarchy, frame, alpha, depth, geometry, window metadata hay class-count summary. WebView chỉ xuất tiêu đề/URL trang đã làm sạch và các nhóm nhiệm vụ, sản phẩm, nội dung hoặc nút phù hợp với screen type; mỗi nhóm được giới hạn số phần tử, không lồng cây con hoặc dump ảnh/counts.

Mỗi record chỉ có một session_id, event_id, captured_at, screen_type và payload liên quan. Capture error chỉ ghi lý do ngắn. Không đọc nội dung đang nhập trong text field/search bar hoặc input.value; URL bỏ query/hash; email/điện thoại được che. Không thay đổi hành vi tự động hóa. Build và runtime chưa được kiểm tra.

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


## CP-35 — Chuyển hướng sang ghi thao tác chạm (2026-12-22)

### Mục tiêu mới
Không dùng DOM để đoán nút/sản phẩm. Ghi đúng thao tác ngón tay người dùng thực hiện; chỉ lưu dữ liệu liên quan trực tiếp đến thao tác và đối tượng được chạm nếu UIKit cung cấp. Không ghi DOM, toàn bộ nội dung trang, ảnh màn hình hoặc cây view đầy đủ.

### Bằng chứng mã nguồn
- TPIOS được khởi tạo như dylib trong tiến trình host app qua `TPIOSBootstrap.m` và `TPIOSEntry.swift`.
- `CHMTouchBackend` chỉ phát HID DOWN/UP; không có đường đọc sự kiện ngón tay thật.
- `TPIOSCaoXu.swift` đang nghe click DOM qua `manualTargetTaps`; không tương đương ghi touch UIKit.
- Có thể nghiên cứu hook `UIApplication.sendEvent` trong tiến trình được inject để thu nhận chuỗi UITouch began/moved/ended. Phải loại touch của overlay TPIOS và touch do HID replay phát ra.

### Dữ liệu tối thiểu dự kiến
Một bản ghi thao tác gồm thứ tự, loại thao tác (tap/hold/swipe nếu phân loại được), tọa độ chuẩn hóa, thời lượng/khoảng cách thời gian, và mô tả target tối thiểu từ view đang nhận touch (class/accessibility identifier/label hoặc title khi có). Không có target rõ ràng thì chỉ lưu tọa độ và thao tác.

### Giới hạn
Với nội dung Lazada chạy trong WKWebView, UIKit có thể chỉ trả về lớp view chứa nội dung, không phải nút hoặc sản phẩm DOM cụ thể. Không quay lại DOM để bù thông tin thiếu. Backend replay hiện chỉ có DOWN/UP; swipe replay chưa được hỗ trợ.

### Trạng thái
CP-35 đã xác minh khả năng kiến trúc ở mức mã nguồn, chưa có recorder code, chưa build và chưa kiểm tra trên iPhone. Bước tiếp theo: triển khai recorder tối thiểu Start/Stop và xuất một bản ghi để người dùng kiểm tra trước khi làm replay.


## CP-36 — Giới hạn an toàn của Touch Recorder

- Không bật hoặc cài một hook toàn cục `UIApplication.sendEvent` để ghi chạm thật trong phiên CP-36.
- `CHMTouchBackend.m` đang dùng chính `UIApplication.sendEvent` để chuyển tiếp `UIEvent`/`UITouch` tổng hợp của TPIOS. Chưa chứng minh được bộ lọc phân biệt chắc chắn event vật lý và event tổng hợp, cũng như không xung đột với hook khác.
- Vì vậy không có recorder thao tác Lazada nào được triển khai ở checkpoint này. Không dùng recorder overlay-only để tuyên bố đã ghi thao tác trên Lazada.
- Toàn bộ quy trình Cào xu hiện tại tiếp tục giữ nguyên; không yêu cầu người dùng thay đổi thao tác hoặc cấu hình.


## CP-39 — Một nút ghi DOM, tự nhận diện và lọc theo màn hình

- Bỏ bộ chọn 5 phân đoạn (Nhiệm vụ / DS sản phẩm / Chi tiết SP / Tìm kiếm / Gian hàng). Giao diện ghi DOM chỉ còn một nhãn hướng dẫn và một nút **Ghi DOM nhiệm vụ này**.
- WebView tự phân loại màn hình từ dấu hiệu DOM hiện có; chỉ xuất nhóm dữ liệu tương ứng. Nhiệm vụ: tối đa 8 thẻ và 2 control/thẻ. Danh sách/tìm kiếm/gian hàng: tối đa 5 liên kết sản phẩm. Chi tiết: tối đa 5 trường tiêu đề/giá và 4 nút hành động liên quan. Tìm kiếm chỉ đọc placeholder, không đọc nội dung người dùng nhập.
- Không còn dump toàn bộ heading, action/link toàn trang hoặc nhóm content chung. URL bỏ query/hash; email/điện thoại được che. Nếu không nhận diện chắc chắn, chỉ ghi lỗi ngắn và không ghi DOM đại trà.
- Native fallback giới hạn tối đa 10 text/control records; loại màn hình ghi rõ chưa phân loại.
- Source commits: `1b0fb39fa0807b0e90427ebc8f52924b0d589d08` và `c87f10b0c4b220cd1182dd6c4cf8e4a43eaeeebd`.
- Không sửa Touch Backend, task automation, thao tác chạm/cuộn/điều hướng/claim. Build, Actions, cài đặt và runtime iPhone: NOT TESTED; người dùng tự chạy workflow.


## CP-40 — Phân biệt danh sách gian hàng và màn hình native Lazada

- DOM-001 được xác định là danh sách gian hàng vì mỗi liên kết có class `storeCard_*` và URL `/shop/<slug>`. Capture tách các liên kết này vào `store_items`; không đưa chúng vào `product_items`.
- Product link không còn được suy ra chỉ từ việc anchor có ảnh. Cần dấu hiệu class product/goods/item-card, URL product/item hoặc tham số định danh sản phẩm; shop link luôn bị loại khỏi product candidates.
- Native search header: `LAAIOSSearchBar` + input placeholder được gắn nhãn `Thanh tìm kiếm native`, trường `search_fields` chỉ chứa placeholder. Đây không phải kết quả tìm kiếm và không ghi nội dung người dùng nhập.
- Native LazMall brand header: `LALazmallHeaderView` + nhãn `Thương Hiệu` được gắn nhãn `Trang thương hiệu LazMall (native)`. Chỉ nhận diện nhóm màn hình; không tuyên bố nhiệm vụ đã hoàn thành hoặc tự động hóa thao tác.
- Payload bỏ mảng rỗng và chỉ dùng các nhóm: `screen_type`, `page_title`, `mission_items`, `product_items`, `store_items`, `search_fields`, `detail_actions`. Native output không xuất cây UIKit hoặc danh sách element thô.
- Giới hạn 5 store/product items giữ nguyên; native traversal/output caps không tăng. Touch backend, HID, scroll, navigation, mission automation và claim flow không đổi.
- Build/Actions/iPhone runtime chưa được chạy; cần user tự build và ghi lại DOM mới để xác nhận phân loại trên thiết bị.

- Follow-up source commit `f486b061ececdd774f32797169e75376c90f2866`: fixed a malformed leftover fragment in the store-page classification condition; the final source was fetched again and checked for the exact clean condition.

## CP-42 — Ghi một lần danh sách nhiệm vụ và liên kết nút thực hiện

1. Mở cửa sổ “Nhiệm vụ hôm nay” trong Lazada, sau đó bật `Ghi DOM thủ công`.
2. Bấm `Ghi DOM nhiệm vụ này` một lần khi danh sách đang mở. Capture gom tất cả `.mission-item-center` đã render trong DOM vào một event `Danh sách nhiệm vụ`, tối đa 40 thẻ; không yêu cầu thẻ phải nằm trong viewport.
3. Trong JSON, kiểm tra `mission_count`, `mission_items`, `mission_items_truncated`, `source_url`. Mỗi `mission_items[]` có `item` và `controls[]`; control có `href` khi có anchor link, cùng `destination_status`.
4. `href_available_navigation_not_verified` chỉ có nghĩa là tìm thấy liên kết khai báo; chưa chứng minh click sẽ đi đúng URL. `requires_user_click_observation` nghĩa là control không cung cấp href đọc được, thường cần quan sát thao tác click thực tế để xác định đích.
5. Capture không tự bấm, không tự cuộn và không kích hoạt lazy-load. Nếu `mission_items_truncated=true`, hoặc nhiệm vụ chưa được tải vào DOM, không coi bản ghi là đầy đủ; tải phần còn lại bằng thao tác thủ công rồi capture lại.

**Giới hạn:** trang đích thực tế của JavaScript/native action hoặc SPA không thể xác định chỉ bằng DOM snapshot. Không tự gán URL đích khi chưa có sự kiện điều hướng quan sát được.


## CP-43 — Ghi control và trang đích khai báo của từng nhiệm vụ

1. Mở danh sách “Nhiệm vụ hôm nay” của LazCoins, bật Ghi DOM thủ công, rồi bấm Ghi DOM nhiệm vụ này một lần.
2. Mỗi mission_items[] tiếp tục có item; bổ sung wrapper (thẻ/class/selector), wrapper_children (tối đa 8 direct-child summaries), controls (tối đa 4 control) và control_status.
3. Control có mission_name, control_type (execute, claim, interactive), selector, onclick_present, data_attributes giới hạn 8 thuộc tính. Href được ghi ở href/destination_url khi có.
4. href_available_navigation_not_verified chỉ xác nhận DOM khai báo href, không xác nhận click sẽ điều hướng đúng đích. requires_user_click_observation yêu cầu người dùng tự bấm và capture/đối chiếu điều hướng thực tế. Không tự click nhiệm vụ hoặc nút nhận thưởng.
5. control_not_found có nghĩa là chưa tìm thấy control tương tác được render trong wrapper tại thời điểm capture; không được tự suy đoán selector hoặc URL.
6. Capture vẫn tối đa 40 nhiệm vụ, 4 control mỗi nhiệm vụ, một event; không tự cuộn, click, claim hoặc kích hoạt lazy-load.

CP-43 status: source-level change committed; Swift build, Actions, install và iPhone runtime chưa kiểm tra. Người dùng tự chạy workflow.


## CP-44 — Ghi nhận trang gian hàng

1. Mở thủ công một gian hàng từ nhiệm vụ LazCoins.
2. Bật Ghi DOM thủ công và bấm “Ghi DOM nhiệm vụ này”.
3. Trang được nhận diện là Gian hàng khi URL có /shop/, có marker shop/seller/store-name đã biết, hoặc có ô tìm kiếm “Tìm trong cửa hàng” cùng ít nhất 2 tín hiệu header: “Gian hàng chính hãng”, “Theo Dõi”, “Cửa hàng N năm”.
4. Payload trang gian hàng chỉ ghi store_page.url và recognition_evidence; không dump toàn bộ DOM, body text, sản phẩm hoặc controls.
5. Nếu vẫn chưa nhận diện, gửi JSON lỗi và URL hiển thị trên thanh địa chỉ/trạng thái chia sẻ (nếu có); không nới điều kiện bằng suy đoán.

CP-44 status: source-level change committed; Swift build, Actions, install và iPhone runtime chưa kiểm tra.


## CP-45 — Build failure do Swift string escaping

- Run #324 failed at Compile Swift sources, TPIOSCaoXu.swift:3103. Regex JavaScript `/cửa hàng\s+\d+\s*năm/i` was embedded in a Swift multiline string without escaping backslashes for Swift.
- Fix: double the backslashes in Swift source so JavaScript receives the intended regex escapes. Do not change store-recognition behavior.
- The workflow was not rerun by the assistant. User runs Actions to verify.


## CP-46 — Thu thập diagnostic khi màn hình chưa phân loại

Nếu bấm “Ghi DOM nhiệm vụ này” và nhận lỗi “Không nhận diện chắc chắn loại màn hình Lazada”, bản mới sẽ kèm object `diagnostic` trong event lỗi. Chỉ gửi JSON sau khi kiểm tra không có dữ liệu riêng tư.

Diagnostic giới hạn gồm URL origin+path (không query/hash), tiêu đề trang đã giới hạn, readyState, kích thước viewport, số lượng selector mission/search/store/product/heading/link, tín hiệu gian hàng dạng true/false và tối đa 6 phần tử con cấp cao nhất với tag/class/id đã giới hạn. Không thu thập body text/HTML, giá trị input hoặc từ khóa tìm kiếm, cookie, storage hay dữ liệu cá nhân.

Nếu vẫn hiện capture_error, sao chép JSON và gửi lại. Không cần tự click nhiệm vụ hoặc thay đổi màn hình để “thử” selector. Diagnostic chỉ giúp xác định classifier nào không khớp; nó không tự khẳng định màn hình đã được nhận diện.

## CP-47 — Ghi cấu trúc WebView theo tab và truy vết nhiệm vụ

### Cách dùng
1. Mở đúng tab Lazada cần khảo sát.
2. Bật **Ghi DOM thủ công**.
3. Bấm **Ghi DOM nhiệm vụ này** để lấy snapshot tab hiện tại. Không cần classifier nhận diện loại trang trước.
4. Sao chép JSON. Mở trang tiếp theo bằng thao tác tay, chờ trang ổn định rồi capture thêm một event.
5. Gửi các event theo thứ tự để đối chiếu nhiệm vụ → wrapper → control → href/đường dẫn quan sát được.

### Payload CP-47
- `screen_type`: tên loại trang nếu classifier cũ nhận diện được; nếu không là `Tab Web (chưa phân loại)`.
- `structure_summary`: document root, tối đa 12 body children và số lượng node/anchor/button/form/mission.
- `interactive_elements`: tối đa 60 thành phần tương tác hiển thị, gồm tag/attrs/path/text đã giới hạn, href sạch, mission context (nếu có) và interaction evidence.
- `mission_candidates`: tối đa 40 thẻ nhiệm vụ; mỗi thẻ có title/path/wrapper path và tối đa 4 controls với href và onclick evidence.
- `source_url` chỉ gồm origin + path; không có query/hash.

### Giới hạn và bảo vệ dữ liệu
Không đọc input.value, search query đang nhập, password, cookie, localStorage/sessionStorage, token/auth; data-* có tên nhạy cảm bị loại. Không dump toàn bộ HTML hoặc body text. Số lượng phần tử và độ dài text/path bị giới hạn. Snapshot không click, không claim, không scroll, không điều hướng.

### Giới hạn truy vết
Một href là bằng chứng có URL, không chứng minh trang đích đã mở. `onclick_present` chỉ chứng minh có thuộc tính onclick; không phát hiện mọi listener được gắn bằng addEventListener hoặc delegated event. CP-47 chưa có before/after diff tự động hoặc MutationObserver. Muốn xác minh đích và trạng thái hoàn thành, cần hai snapshot theo trình tự thao tác tay hoặc bằng chứng runtime bổ sung; không suy đoán route từ nhãn nút.
