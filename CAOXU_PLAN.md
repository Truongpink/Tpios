# Kế hoạch & Checkpoint — Chạm Cào xu Lazada

Cập nhật: 2026-11-17  
Repo: `Truongpink/Tpios` · Nhánh duy nhất được phép: `main`  
File automation chính: `TPIOSCaoXu.swift`

## 1. Mục đích và nguyên tắc bảo toàn

Tài liệu này là sổ tiến độ chuẩn của tính năng Cào xu. Mọi phiên làm việc tiếp theo phải đọc tài liệu này trước khi sửa code và cập nhật trạng thái sau mỗi lần kiểm thử.

**Không làm mất chức năng đã chạy được:**
- Không viết lại toàn bộ luồng automation chỉ để sửa một lỗi cuộn.
- Không sửa Chạm thủ công, Sale hoặc module ngoài phạm vi Cào xu.
- Trước mỗi lần sửa: fetch phiên bản mới nhất từ `main`, đọc đúng hàm liên quan, kiểm tra SHA; không dựa vào code hoặc SHA cũ trong hội thoại.
- Mỗi thay đổi phải có phạm vi nhỏ, ghi rõ chức năng nào bị tác động và kiểm tra hồi quy các mục đã xác nhận hoạt động.
- Không xóa selector, log chẩn đoán, cơ chế HID, nhận diện nhiệm vụ hoặc retry đang có nếu chưa chứng minh được chúng là nguyên nhân lỗi.
- Chỉ dùng nhánh `main`; không tạo nhánh.
- Không chạy GitHub Actions/Codemagic/build nếu chưa được anh cho phép rõ ràng.

## 2. Checkpoint hiện tại

**Mốc mã nguồn:** commit `2b356fe56c3d2b87de47f41cc0b1e60712f37fd5`  
**Blob `TPIOSCaoXu.swift`:** `61b48bbca154c511ef3b62a53a24d11af3ea334c`  
**Trạng thái:** đã fetch xác minh file trên `main`; chưa chạy build và chưa có xác nhận runtime cho các thay đổi mới.

Checkpoint này giữ nguyên selector/HID Nhận xu đã được người dùng xác nhận hoạt động; bổ sung nhận diện hộp thoại có tiêu đề chứa số xu và nút `OK`, chạm OK bằng HID rồi mới xác minh trạng thái nhận. Tìm nút `Kiếm thêm` bằng nhãn hiển thị chính xác trên toàn DOM và không còn phụ thuộc card Điểm danh phải đang hiển thị nếu URL Điểm danh đã được xác nhận. Các thay đổi này mới ở mức code, cần runtime test. Phần cuộn danh sách vẫn đang lỗi và **không đánh dấu hoàn thành**.

### Trạng thái chức năng

| Hạng mục | Trạng thái | Bằng chứng / ghi chú |
|---|---|---|
| Chạm tay nút Điểm danh và ghi DOM | 🟢 Đã ghi nhận | Log thực tế có selector `#lazcoins-check-in-button` và DOM chain |
| Chạm tay nút Nhận và ghi DOM | 🟢 Đã ghi nhận | Log thực tế có selector `.mission-item-btn-claim` |
| Tự chạm nút Nhận xu | 🟢 Người dùng xác nhận hoạt động | Xác nhận mới nhất: “Chạm nhận xu được rồi” |
| Nhận diện nút Nhận bằng `.mission-item-btn-claim` | 🟢 Có trong mã | Được bổ sung vào các bước quét/xác minh claim |
| Nhận diện nút Điểm danh | 🟡 Có selector trong mã | Đã thêm nhận diện và HID tap; cần xác nhận runtime sau build |
| Tự mở Kiếm thêm từ trang Điểm danh | 🟡 Đã nới nhận diện | Tìm nhãn chính xác trên toàn DOM, bỏ điều kiện card Điểm danh còn hiện; cần xác nhận runtime |
| Nhận diện danh sách nhiệm vụ `.mission-item-center` | 🟡 Có trong mã | Đã dùng để xác định trang và đồng bộ tên nhiệm vụ; cần kiểm tra khi trang tải động |
| Đồng bộ tên nhiệm vụ vào danh sách nội bộ | 🟡 Có trong mã | Đã từng ghi nhận đồng bộ số nhiệm vụ; cần kiểm thử lại với danh sách đầy đủ |
| Cuộn đúng vùng danh sách nhiệm vụ | 🔴 Chưa hoạt động đúng | Người dùng xác nhận vẫn cuộn ra trang Điểm danh, không thực hiện nhiệm vụ |
| Tìm và mở từng nhiệm vụ | 🔴 Chưa xác nhận hoàn chỉnh | Cần kiểm tra từ thẻ nhiệm vụ thật đến trang chi tiết |
| Xử lý hộp thoại OK sau khi nhận xu | 🟡 Đã có code | Tìm nút OK trong hộp thoại có nội dung số xu, chạm HID rồi xác minh lại; chưa runtime test |\n| Theo dõi hoàn thành nhiệm vụ | 🔴 Chưa xác nhận | Chỉ đánh dấu hoàn thành sau khi hộp thoại OK đóng và trạng thái nút Nhận đổi; cần kiểm thử |
| Quay lại trang Kiếm thêm sau mỗi nhiệm vụ | 🔴 Chưa ổn định | Lazada có thể đưa về trang Điểm danh; cần xác nhận tự mở lại Kiếm thêm và trở lại danh sách |
| Chọn nhiệm vụ chưa hoàn thành tiếp theo | 🔴 Chưa xác nhận | Không lặp nhiệm vụ đã hoàn tất/đã xử lý |
| Tổng kết khi hết nhiệm vụ | 🔴 Chưa xác nhận | Chỉ kết thúc khi đã quét hết danh sách và không còn nhiệm vụ mới |

Quy ước: 🟢 = người dùng xác nhận chạy được hoặc có bằng chứng runtime rõ; 🟡 = đã có code nhưng chưa xác nhận đủ; 🔴 = đang lỗi/chưa hoàn thành. Không nâng trạng thái chỉ vì code đã được thêm.

## 3. Lộ trình triển khai theo checkpoint

### CP-01 — Giữ nguyên các thao tác đã chạy được
- [x] Nút Nhận xu được nhận diện bằng selector thực tế.
- [x] Người dùng xác nhận chạm Nhận xu hoạt động.
- [ ] Kiểm tra hồi quy: claim vẫn chạm đúng thẻ, không chạm nhầm nhiệm vụ khác.
- Tiêu chí đạt: chạy thử trên danh sách thật và xác nhận xu được Lazada nhận.

### CP-02 — Vào đúng trang Kiếm thêm
- [ ] Bắt đầu automation không làm mất trang Lazada hiện tại.
- [ ] Nhận diện đúng trang Điểm danh bằng selector thực tế.
- [ ] Chạm đúng nút mở Kiếm thêm.
- [ ] Xác nhận URL/trạng thái DOM đã chuyển sang trang có danh sách nhiệm vụ.
- Tiêu chí đạt: log xác nhận `.mission-item-center` xuất hiện trước khi bất kỳ thao tác cuộn/quét nhiệm vụ nào chạy.

### CP-03 — Khóa đúng vùng cuộn của danh sách
- [ ] Chụp chẩn đoán cấu trúc DOM của thẻ nhiệm vụ, ancestor, `overflow-y`, `scrollHeight`, `clientHeight`, `scrollTop`.
- [ ] Xác định đúng scroll container thực tế; không đoán theo `document.scrollingElement`.
- [ ] Chỉ cuộn container đã xác minh chứa danh sách nhiệm vụ.
- [ ] Sau mỗi lần cuộn, xác nhận URL vẫn là trang nhiệm vụ và các thẻ nhiệm vụ vẫn tồn tại.
- [ ] Nếu mất trang hoặc không còn thẻ nhiệm vụ: dừng cuộn, ghi log nguyên nhân; không tự cuộn tiếp trang Điểm danh.
- Tiêu chí đạt: cuộn qua nhiều màn hình, danh sách nhiệm vụ vẫn hiện và các thẻ mới được phát hiện.

### CP-04 — Quét và lập hàng đợi nhiệm vụ
- [ ] Quét toàn bộ thẻ nhiệm vụ, kể cả thẻ tải thêm khi cuộn.
- [ ] Chuẩn hóa tên và loại bỏ trùng lặp.
- [ ] Giữ trạng thái đã hoàn thành/đã thử khi danh sách được đồng bộ lại.
- [ ] Không coi việc nhìn thấy nút hoặc chạm nút là hoàn thành nhiệm vụ.
- Tiêu chí đạt: số lượng và tên nhiệm vụ trong log khớp danh sách Lazada thực tế.

### CP-05 — Mở và thực hiện nhiệm vụ
- [ ] Chọn nhiệm vụ chưa hoàn thành đầu tiên.
- [ ] Xác minh đã rời danh sách và vào đúng trang chi tiết nhiệm vụ.
- [ ] Thực hiện theo loại nhiệm vụ đã nhận diện (tìm kiếm, xem sản phẩm, video, trò chơi, ghé thăm/thử thách…); mỗi loại phải có điều kiện hoàn thành riêng.
- [ ] Không đánh dấu hoàn thành nếu chỉ mới gửi HID.
- Tiêu chí đạt: một nhiệm vụ cụ thể được Lazada xác nhận hoàn thành.

### CP-06 — Quay lại và xử lý tuần tự
- [ ] Sau khi hoàn thành, quay về trang danh sách Kiếm thêm bằng luồng điều hướng đã xác minh.
- [ ] Cập nhật trạng thái nhiệm vụ hoàn thành.
- [ ] Bắt đầu lại từ nhiệm vụ chưa hoàn thành đầu tiên; bỏ qua nhiệm vụ đã hoàn thành.
- [ ] Nếu Lazada yêu cầu bấm Nhận, dùng luồng claim đã hoạt động; nếu trạng thái đã xác nhận hoàn thành và không cần claim thì không bấm thừa.
- Tiêu chí đạt: hoàn thành liên tiếp ít nhất 2 nhiệm vụ khác nhau, quay lại đúng danh sách sau từng nhiệm vụ, không lặp nhiệm vụ.

### CP-07 — Quét hết danh sách và kết thúc an toàn
- [ ] Cuộn đến cuối danh sách bằng đúng container.
- [ ] Chờ nội dung tải thêm rồi quét lại trước khi kết luận hết nhiệm vụ.
- [ ] Chỉ dừng khi không còn thẻ mới và không còn nhiệm vụ chưa hoàn thành.
- [ ] Báo cáo số nhiệm vụ hoàn thành, nhiệm vụ bỏ qua và lý do dừng.
- Tiêu chí đạt: một phiên chạy hoàn chỉnh, không lặp vô hạn, không rời nhầm trang.

## 4. Quy trình kiểm thử và cập nhật tiến độ

Mỗi lần test ghi một mục mới ở phần 5:
1. Commit/blob đang test.
2. Build có thành công hay không (chỉ ghi khi có kết quả thật).
3. Hành động đã thử và kết quả Lazada thực tế.
4. Log quan trọng (đặc biệt URL, số thẻ nhiệm vụ, scroll container, scrollTop/scrollHeight, tên nhiệm vụ, trạng thái điều hướng).
5. Mục nào chuyển 🟡/🔴 sang 🟢; mục nào bị hồi quy.
6. Quyết định checkpoint tiếp theo.

**Quy tắc bảo vệ:** nếu một thay đổi làm hỏng mục 🟢, dừng phát triển tính năng mới; sửa hồi quy trước. Không xóa checkpoint cũ. Mỗi lần cập nhật tài liệu phải giữ lại lịch sử bên dưới.

## 5. Nhật ký checkpoint

### 2026-11-17 — CP-08: Bổ sung xác nhận nhận xu và mở lại Kiếm thêm\n- Commit: `2b356fe56c3d2b87de47f41cc0b1e60712f37fd5`\n- Blob `TPIOSCaoXu.swift`: `61b48bbca154c511ef3b62a53a24d11af3ea334c`\n- Giữ nguyên thao tác chạm `.mission-item-btn-claim` đã được người dùng xác nhận.\n- Bổ sung tìm nút `OK` trong hộp thoại có nội dung số xu; gửi HID DOWN/UP; chờ hộp thoại đóng rồi mới xác minh trạng thái claim.\n- Nới tìm nút `Kiếm thêm` theo nhãn chính xác trên toàn DOM; không bắt buộc card Điểm danh vẫn đang hiển thị nếu URL và lần chạm Điểm danh đã được xác nhận.\n- Trạng thái: đã cập nhật và fetch xác minh source; chưa build/runtime test.\n- Hạng mục cuộn danh sách vẫn 🔴, chưa sửa trong checkpoint này.\n\n### 2026-11-17 — CP-00: Baseline hiện tại
- Commit: `3806a6e8e5d85dd08b1e72c53ebaeb8573b72dfc`
- File: `TPIOSCaoXu.swift`
- Blob: `c8c969c857f555f361b1638ab51dd025b8399e94`
- Đã có: selector nhận xu thực tế, HID claim, nhận diện thẻ nhiệm vụ, logic thử xác định vùng cuộn và chặn cuộn trang khi nút Điểm danh còn hiện.
- Người dùng xác nhận: thao tác Nhận xu hoạt động.
- Lỗi còn lại: cuộn vẫn thoát về trang Điểm danh, không thực hiện nhiệm vụ.
- Build/runtime của commit này: chưa xác nhận trong checkpoint.
- Việc tiếp theo: CP-03 — chẩn đoán DOM và xác định chính xác scroll container trên trang danh sách; không sửa phần claim đang chạy.

## 6. Phạm vi không được tự ý thay đổi
- Chỉ tập trung `TPIOSCaoXu.swift` trừ khi có bằng chứng bắt buộc phải sửa file khác.
- Không thay đổi luồng Chạm thủ công hoặc Sale.
- Không thay đổi selector claim đã được xác nhận hoạt động nếu không có bằng chứng lỗi.
- Không chạy Actions/build khi chưa có sự cho phép rõ ràng.


### 2026-11-17 — CP-09: Sửa lỗi biên dịch Swift từ Actions
- Actions run: `44020154119` · job `133827451603` · bước `Compile Swift sources`.
- Lỗi gốc: ba regex JavaScript dùng `\s` trong Swift multiline string tại dòng 635, 642 và 664 gây `invalid escape sequence in literal`.
- Sửa đúng ba chỗ bằng cách escape thành `\\s` trong source Swift để JavaScript nhận lại `\s` khi chạy.
- Không thay đổi logic nhận diện/chạm Điểm danh, Nhận xu, nút OK, Kiếm thêm hoặc cuộn nhiệm vụ.
- Source đã được cập nhật và fetch xác minh trên `main`; blob mới: `a7f33d2968ee5ed843526bb69c1504a973878931`.
- Commit sửa source: `ff00562402440b6db5c3fc7163e25b7c57389a29`.
- Trạng thái: đã sửa nguyên nhân compile được log chỉ ra; **chưa chạy lại Actions**, chưa xác nhận build pass.


### 2026-11-17 — CP-10: Thu nhỏ khung và tiếp tục từ trang Điểm danh
- Thu nhỏ kích thước mở mặc định của khung Cào xu từ 320 × 520 pt xuống 220 × 300 pt; giữ nguyên khả năng kéo/resize và giới hạn resize hiện tại.
- Sửa điều kiện mở Kiếm thêm: khi automation đang chạy và URL hiện tại trùng URL trang Điểm danh đã lưu, cho phép tìm/chạm nút Kiếm thêm mà không bắt buộc phải có thao tác Điểm danh trong chính phiên hiện tại. Điều này hỗ trợ nút Tiếp tục khi người dùng đã đứng sẵn ở trang xu.
- Không đổi selector .mission-item-btn-claim, luồng nhận xu/OK, thao tác Điểm danh, Chạm thủ công hoặc Sale.
- Source cập nhật trên main; chưa chạy Actions/build và chưa có xác nhận runtime.


### 2026-11-17 — CP-11: Khôi phục luồng chạm Kiếm thêm đã chạy tốt
- Đối chiếu source cũ tại ref 28a67d1: nút Kiếm thêm được tìm trực tiếp bằng selector `.lazcoins-check-in-date`, lấy tâm phần tử và gửi HID DOWN/UP.
- Khôi phục selector DOM cụ thể thay cho quét toàn bộ `body *` theo nhãn chữ và gom ứng viên duy nhất.
- Yêu cầu trang Điểm danh và thẻ Điểm danh hiện diện; giữ nhận diện URL đã lưu, chờ 2 giây sau khi bắt đầu và cơ chế retry 20 giây tối đa 3 lần.
- Bỏ điều kiện so sánh `appWindow()` với `webView.window` vì luồng cũ đã gửi HID trực tiếp theo tọa độ chuyển đổi trong WebView window và không có điều kiện này.
- Không đổi nhận xu, OK, xử lý nhiệm vụ, cuộn danh sách hoặc khung menu.
- Chưa chạy Actions/build; cần kiểm tra runtime sau khi người dùng build.

### 2026-12-07 — CP-12: Trạng thái nhiệm vụ theo ngày, log và chẩn đoán cuộn

- Starting commit: a9c40278809962f615737fd152bce3dd72671007
- Source commits: 32b80ddaaae64c6858de39e435ea44995f48f6c4, sau đó 39b408b35039f068eda9e154b787b1096e4a81b4.
- Source blob cuối: TPIOSCaoXu.swift = 11117254c351c6df4bd4fe27eebbc6df7ab729aa.
- Đã thêm khóa ngày địa phương vào trạng thái lưu. Khi sang ngày mới, danh sách và cờ hoàn thành cũ được làm mới trước khi đồng bộ nhiệm vụ mới.
- Đã thay placeholder missionScroll bằng chẩn đoán ancestor cuộn của danh sách: scrollTop, scrollHeight, clientHeight, số thẻ và tên phần tử mục tiêu; log chỉ ghi khi chữ ký số liệu thay đổi.
- Tăng điều kiện xác nhận cuối danh sách từ 2 lên 3 lần quét ổn định.
- Trang chi tiết nhiệm vụ không còn gọi thẳng window.scrollBy; script tìm phần tử cuộn có thể cuộn, sau đó mới thay đổi scrollTop.
- Khung log và nút sao chép hiện lấy cả log automation, không chỉ log [CHẠM TAY].
- Khi app trở lại foreground, observer được bật lại; automation không tự tiếp tục thao tác đang dở để tránh lặp nhiệm vụ.
- Xác minh nhiệm vụ không còn đánh dấu hoàn thành chỉ vì nút Nhận biến mất; cần có marker hoàn thành rõ ràng trên thẻ. Điểm danh và Nhận xu vẫn là hai hành động riêng.
- RESEARCHED: đã đọc source 2.255 dòng, ECC Master/Execution/Verification/Permissions và tài liệu dự án.
- IMPLEMENTED: các thay đổi nêu trên trong TPIOSCaoXu.swift.
- NOT TESTED: chưa chạy build/Actions, chưa cài lên thiết bị, chưa có DOM/runtime log mới để xác nhận scroll container thật.
- Giới hạn còn lại: các loại nhiệm vụ search/product/video/game/notification chưa có handler riêng; code hiện chỉ xử lý loại cuộn/lướt tổng quát và claim. Không tuyên bố tự động hoàn tất mọi loại nhiệm vụ.
- Giới hạn iOS: khi app vào nền hoặc bị hệ thống kết thúc, không thể bảo đảm timer/WebView automation tiếp tục chạy. Người dùng cần mở lại app và bấm Bắt đầu/Tiếp tục để chạy automation.
- Kết luận: đây là checkpoint IMPLEMENTED, chưa VERIFIED. Phần cuộn danh sách vẫn cần kiểm thử runtime trước khi đánh dấu hoàn thành.


- CP-12 follow-up source commit: 4815b304722b3c331057c12eafe3f90281cc6be6; source blob: 63897386ffeb45d563c346501c310d074380208a.
- Bổ sung log scrollHeight/clientHeight và nhận diện cả document scroll fallback khi nút Điểm danh không còn hiển thị.
- Khi không tìm thấy vùng cuộn hoặc vùng cuộn không di chuyển, automation chuyển sang tạm dừng an toàn; không coi đó là đã hết nhiệm vụ.
- Chỉnh log xác minh hoàn thành để không nhầm lẫn bước hoàn thành nhiệm vụ với bước bấm Nhận xu.


- CP-12 follow-up source commits: f434280ee91cfde0684db51621454b65320b50a8 and c2dcb91c07e99785b971e7c40b28645689e67556; final source blob: 68dd32b5ca4de9f849c8629566d88f71e8fde1af.
- Trạng thái lưu cũ chưa có khóa ngày cũng được xem là snapshot cũ và làm mới; tránh giữ nhầm cờ hoàn thành từ phiên bản trước khi nâng cấp.


## CP-13 — 2026-12-07: Tinh gọn log và giữ thẻ nhiệm vụ

- Source commit: b22a6f0cb84daa96c2bc5880bee9661ab030d307.
- Source blob: f55d40944d5e5ef74f73ac73e151ef8f5851e63f.
- IMPLEMENTED: bỏ log thường xuyên về thay đổi màn hình, URL nội bộ, dump DOM/HTML/native UI, số liệu cuộn và từng lần cuộn; rút gọn log thao tác thủ công; giới hạn lịch sử log trong bộ nhớ còn 250 dòng.
- IMPLEMENTED: đồng bộ nhiệm vụ dùng tiêu đề thẻ hợp lệ thay vì bắt buộc tiêu đề phải khớp danh sách từ khóa nhiệm vụ đã biết. Số nhiệm vụ mới được tính theo khóa tên duy nhất, không thể hiển thị số âm.
- IMPLEMENTED: bổ sung `.mission-item-btn` vào selector tìm nút trong thẻ nhiệm vụ, gồm bước dò hành động và dò nút nhận.
- IMPLEMENTED: log rõ nhiệm vụ chưa hỗ trợ và nhiệm vụ không tìm thấy thẻ sau 3 lần thử.
- NOT TESTED: Swift build, workflow, cài đặt và DOM Lazada runtime.
- COVERAGE LIMIT: handler thực thi vẫn chỉ có luồng scroll/visit và claim; search/product/video/game/notification vẫn chưa có handler chuyên biệt. Việc mở rộng selector chưa chứng minh click thành công trên mọi mẫu thẻ.
- Next: người dùng chạy workflow và test trên iPhone; gửi log mới nếu nhiệm vụ vẫn không tìm được nút. Log kỹ thuật chi tiết cần được bật có mục tiêu theo lỗi, không trộn vào log chính.

- CP-13 source follow-up: commit `9769120e40fe6028ff5636bbb02492ad4b3b93c2`; source blob `c763bee847f6d6f1e9af16c756c752612d0e8e16`. Removed the remaining verbose Kiếm thêm tap-geometry dump from the user-facing log.


## CP-14 — 2026-12-08: Ưu tiên URL danh sách nhiệm vụ đã xác nhận

- Source commit: `2e3ba6e460d6059a784f1a18d692c4be42c9f5d9`.
- Nguyên nhân từ source/log: khi `.lazcoins-check-in-date` tồn tại duy nhất, luồng mở danh sách vẫn gửi HID theo tọa độ DOM; URL danh sách đã được xác nhận chỉ được dùng khi không tìm thấy control. Log runtime cho thấy hit-test nhận `WKChildScrollView`, không chứng minh đã chạm đúng nút.
- IMPLEMENTED: ưu tiên điều hướng trực tiếp đến `missionsPageURL` đã lưu từ trang có `.mission-item-center`; chỉ dùng click DOM khi chưa có URL hợp lệ; bỏ HID tọa độ cố định khỏi luồng mở danh sách.
- IMPLEMENTED: vẫn chờ observer xác nhận `.mission-item-center`; lần mở thất bại được retry có giới hạn, không coi việc gọi điều hướng/click là thành công.
- NOT TESTED: Swift build, GitHub Actions và runtime trên iPhone/Lazada.
- Giữ nguyên luồng Điểm danh, claim xu, xử lý thẻ và scroll nhiệm vụ.

## 2026-12-08 — CP-15: Sửa nhận diện nút Kiếm thêm và URL điều hướng

- Source commit: `332d457eca1b350ee1d1148189c5387edde395e8`.
- Đối chiếu lịch sử commit `0c45a6814f0e5553239a4502f703f2b2678884d6`: logic nhận diện nút bằng nhãn chính xác “Kiếm thêm” / “Kiếm thêm xu” đã bị thay bằng selector `.lazcoins-check-in-date`.
- Source hiện tại đã dùng selector date-card làm điểm click; nếu không tìm được ancestor tương tác, code gọi `click()` trực tiếp trên div. Log người dùng ghi nhận `click DOM (div)` nhưng không mở danh sách, phù hợp với lỗi chọn sai control.
- Sửa: nhận diện nhãn Kiếm thêm chính xác; chỉ chọn ancestor có semantics tương tác (anchor/button/role/onclick/tabindex hoặc class button); không click fallback div chung.
- Nếu control có href hợp lệ trên host Lazada, điều hướng theo href. URL danh sách được xác nhận từ `.mission-item-center` nay lưu thêm URL đầy đủ, giữ query string và bỏ fragment; URL cũ vẫn có fallback tương thích.
- Xác nhận vào danh sách vẫn yêu cầu observer thấy `.mission-item-center`; không coi click event là thành công.
- Giữ nguyên điểm danh, claim xu, xử lý nhiệm vụ và giới hạn retry hiện có.
- Build, workflow và runtime iPhone/Lazada: NOT TESTED. Cần kiểm thử trên thiết bị để xác nhận nhãn/ancestor thực tế và hành vi điều hướng.

## 2026-12-15 — CP-16: Sửa đường vào Kiếm thêm và bỏ qua nhiệm vụ chưa hỗ trợ

- Starting source commit: `ecc8e2f90f3033cfc2bb79927186566c61796b83`.
- Source commit: `e75e2fe96367f92cb622069f8ac2feda87a4c21c`.
- Evidence: video người dùng gửi dài 170,8 giây. Ở phần hiển thị log, automation thử URL danh sách nhưng màn hình vẫn ở trang Xu/Điểm danh cùng luồng sản phẩm; sau đó log ghi kích hoạt control DOM dạng `div`, rồi báo không xác nhận được `.mission-item-center` sau 3 lần. Đây là quan sát từ video, không phải DOM runtime.
- Root cause từ source: URL danh sách đã lưu không được xóa khi sang ngày mới; do đó route cũ có thể bị dùng lại. Mỗi lần retry vẫn ưu tiên tải URL đã lưu. Fallback gọi `target.click()` trên target có class gợi ý button; log “đã kích hoạt” chỉ chứng minh script gọi click, không chứng minh Lazada điều hướng.
- Root cause về skip: loại nhiệm vụ chỉ được phân loại sau khi đã tìm thấy nút hành động. Nhiệm vụ không hỗ trợ nhưng thiếu/khác selector nút có thể bị mắc ở bước tìm action thay vì được bỏ qua ngay.
- IMPLEMENTED: xóa URL danh sách cũ khi reset ngày; chỉ thử URL lưu một lần trong lần vào trang Điểm danh; lần thử sau chuyển sang control hiện tại.
- IMPLEMENTED: bỏ synthetic `target.click()` ở fallback. Chọn điểm nằm trong control theo `elementFromPoint`, gửi HID DOWN/UP qua đúng cửa sổ WebView và chờ observer xác nhận `.mission-item-center`. Không ghi nhận mở thành công chỉ vì gửi HID.
- IMPLEMENTED: sau bước quét Nhận xu độc lập, nhiệm vụ không thuộc loại `scroll` được ghi lý do và bỏ qua trước khi tìm nút hành động. Nhiệm vụ bị `scrollIntoView` nhưng không vào vùng nhìn thấy sau 3 lần cũng được bỏ qua, không đánh dấu hoàn thành.
- Bảo vệ: không sửa thân hàm Điểm danh `tapCheckInIfNeeded`, không sửa selector/luồng HID claim `.mission-item-btn-claim`, không sửa xử lý hộp thoại OK.
- NOT TESTED: Swift compile/build, GitHub Actions, cài đặt và runtime Lazada trên iPhone. Việc chọn điểm HID theo DOM cần xác nhận trên thiết bị; nếu overlay che cả các điểm hợp lệ, code sẽ không báo thành công và cần DOM/native evidence mới.
- Next: người dùng tự chạy workflow và kiểm tra log: URL route chỉ thử một lần; HID Kiếm thêm; danh sách `.mission-item-center` xuất hiện; nhiệm vụ unsupported có log skip; Điểm danh và Nhận xu không hồi quy.


## 2026-12-15 — CP-17: Cho phép hoàn tất pha cuộn trên trang nhiệm vụ

- Starting source commit: `b5ab603f6af1faaec003c7620d7ea4c1d52b506d`.
- Source commit: `00280a9ef81f109a25ae78f5e90d82560d9b0432`.
- Evidence: xem video người dùng dài 170,8 giây. Sau khi danh sách nhiệm vụ xuất hiện, giao diện mở trang gian hàng PUMA; nút **Nhận** và phần thưởng **600 xu** vẫn hiện ở phần sản phẩm. Khung hình cuối vẫn ở trang gian hàng, chưa thấy quay về danh sách.
- Root cause VERIFIED from source: `driveAutomation(in:)` có guard chỉ cho phép tiếp tục khi URL hiện tại bằng `missionsPageURL`, trừ hai phase `.waitingForPage` và `.returning`. Khi chuyển sang `.scrolling` trên trang chi tiết, URL khác danh sách nên hàm return ngay; timer cuộn 15 giây và bước chuyển sang quay lại danh sách không bao giờ chạy. Điều này khớp với video còn mắc tại trang PUMA.
- IMPLEMENTED: cho phép `.scrolling` tiếp tục trên trang chi tiết dù URL khác `missionsPageURL`. Sau thời lượng đã cấu hình, state machine có thể chuyển sang `.returning` và thực hiện luồng quay về danh sách hiện có.
- Không thay đổi điểm danh, selector/luồng claim trên danh sách, hộp thoại OK, phân loại nhiệm vụ hoặc workflow.
- NOT TESTED: Swift compile/build, GitHub Actions, cài đặt và runtime Lazada. Video không cung cấp DOM của nút Nhận trên trang chi tiết; chưa xác nhận nút 600 xu được bấm hoặc phần thưởng đã nhận.
- Next: người dùng tự build/test; dùng video màn hình để xác nhận trang PUMA được cuộn, tự quay về danh sách, sau đó nút Nhận được xử lý và trạng thái hoàn thành được xác minh. Nếu nút Nhận chỉ tồn tại trên trang chi tiết và không xuất hiện ở thẻ danh sách, cần một video sau bản sửa để thiết kế handler chính xác, không click mù.

## 2026-12-15 — CP-18: Voucher popup guard and timed visit coverage

- Source commits: `8dcbe79c031f06d357d8d4d615cf49a392ddc3e8`, followed by `7a20ed842e55cdc262bdd97e16f45c362a528190`.
- Popup handling: the WebView observer now looks for the visible “Exclusive Voucher” heading, searches its popup container for a uniquely identifiable close control (X/close/dismiss), and sends HID DOWN/UP only when exactly one candidate is found. While the popup is present, normal mission automation is held. Ambiguous or missing close controls are not tapped. A later observer pass must confirm the popup disappeared; the tap itself is not treated as proof.
- Task coverage: both WebView and native task paths now permit the existing timed visit/scroll state machine for `scroll`, `product`, and `video` tasks. Existing task-specific duration parsing is retained. This is an execution attempt, not proof that Lazada marked the task complete.
- Still unsupported: `search`, `game`, `notification`, and `other` tasks have no verified task-specific interaction/completion handler and remain safely skipped. Do not mark them complete or add blind actions without task-page DOM evidence.
- Protected: check-in, `.mission-item-btn-claim`, claim confirmation/OK flow, mission-list entry, and prior return-state logic were not intentionally changed.
- NOT TESTED: Swift compile/build, GitHub Actions, install, and live Lazada runtime. The screenshot does not expose the popup's DOM; the close-control selector must be validated on device. Product/video timed visits also require runtime verification.
## 2026-12-15 — CP-19: Watchdog and automatic recovery from blocked tasks

- Source commits: 8c25f9f590c767a65eed95e34dae9983fc96da25 and 56f7e416bcf9641f4c59d85b81a238539e4c89ff.
- Popup recovery: if the visible Exclusive Voucher popup has no uniquely identifiable close control, do not tap an uncertain coordinate; abandon the current task and start return navigation. If already on the mission list, skip the blocked task and continue scanning.
- WebView task-page watchdog: waitingForPage is bounded at 25 seconds. On expiry, enter the shared return path. The existing intentional task visit duration remains respected during scrolling.
- Return recovery: try WebView Back; if unavailable, load the previously validated mission-list URL. If the list is not confirmed after 12 seconds, retry that URL once; after 25 seconds without confirmation, mark the current task attempted (not completed) and release the state machine to continue.
- Native recovery: missing scroll container waits no longer than 25 seconds; invalid scroll view transitions to return. Missing WebView or missing return URL no longer leaves the native state machine locked indefinitely; the current task is safely abandoned.
- Completion semantics unchanged: skipped/attempted is not completed; check-in, claim selector, OK confirmation path are preserved.
- NOT TESTED: Swift compile, build, Actions, install, and live Lazada runtime. The 25-second timeout is source-level logic only until device test confirms observer cadence and navigation behavior.
- Follow-up source commit 47254bb0fc65867c31616d99fc095b024fcdbc4c: recovery also handles a blocked popup when no task index is active; reloads the already-confirmed mission-list URL once if the popup overlays that list, and uses Back/list URL directly when popup is detected outside a selected task.
- Follow-up source commit e49d46fa07ac47923db8259627fa0e16f2e6c9ea: when WebView Back is unavailable, recovery waits 25 seconds before loading the validated mission-list URL, matching the requested 20–30 second fallback window.

## 2026-12-15 — CP-20: Product/video timed-visit gate correction

- Source commit: `9e6b4b0914041680c4ea4420bcc30aa8db122e69`.
- Verified source defect: the WebView `.selecting` state had a hard-coded `kind == "scroll"` gate even though `supportsTimedVisitHandler` already declared `scroll`, `product`, and `video`. This caused product/video tasks to be rejected before their supported timed-visit path could run.
- Changed the gate to call `supportsTimedVisitHandler(for:)`, aligning selection with the existing handler declaration. Product/video now use the existing open → wait for task page → timed scroll → return path; this does not prove task-specific completion requirements such as viewing two products.
- Search, game, notification, and other tasks remain without dedicated verified handlers. Their interaction requirements cannot safely be inferred from task titles alone; require actual task-page DOM/controls and completion signals before implementation.
- Scroll card lookup still needs device evidence for the reported three-attempt miss. No selector broadening was made without DOM evidence.
- NOT TESTED: Swift compile/build, Actions, install, live Lazada runtime.


## 2026-12-15 — CP-21: Tách Tiến trình Tool và Log chẩn đoán

- Source commit: aed205ee492e7116b405143321f9b9af2767a5af.
- UI: thêm khu vực “TIẾN TRÌNH TOOL” ngay dưới thanh tiến độ nhiệm vụ; hiển thị bước hoạt động mới nhất kèm thời gian.
- Log: appendLog vẫn cập nhật tiến trình, nhưng chỉ lưu vào log các sự kiện Điểm danh/Nhận xu, kết quả hoàn thành và thông báo lỗi/chặn/bỏ qua quan trọng.
- Giới hạn: tiến trình hiện hiển thị trạng thái gần nhất, không phải lịch sử nhiều dòng; log vẫn giới hạn 250 sự kiện.
- Không thay đổi state machine, selector, thuật toán nhiệm vụ, claim/OK hoặc recovery.
- Build / Actions / install / runtime: NOT TESTED. Cần người dùng chạy workflow thủ công và kiểm tra bố cục, nội dung tiến trình và log trên thiết bị.


## 2026-12-15 — CP-22: Chẩn đoán chính xác Điểm danh và nhận diện thẻ nhiệm vụ

- User-reported runtime evidence: selector Điểm danh báo không tìm thấy duy nhất; Product/Scroll báo không tìm đúng thẻ sau ba lần; app foreground warnings lặp; Search/Other/Game/Notification bị bỏ qua.
- Source audit: #lazcoins-check-in-button được đọc bằng querySelector() và chỉ trả count 0/1 dựa trên phần tử đầu tiên có hiển thị. Vì vậy thông báo cũ không phân biệt selector vắng mặt, phần tử ẩn hay nhiều phần tử.
- Implemented: check-in diagnostic now counts all matching elements and visible matches; tapping still requires exactly one visible match. Log differentiates absent, hidden, and multiple-visible cases. No blind tap or selector fallback added.
- Implemented: after three failed mission-card matches, log now includes up to eight visible DOM mission-card titles, enabling evidence-based correction of title normalization/matching.
- Implemented: foreground message now says the TPIOS app resigned active state; UIApplication.willResignActive is not sufficient evidence that Lazada alone lost foreground.
- Protected: check-in HID path, claim selector/OK flow, task state machine, retry limit, timed-visit handlers, recovery and task completion rules.
- Search/Game/Notification/Other: still unsupported. No page DOM or verified completion signals were available to implement them safely.
- Build / Actions / install / live runtime: NOT TESTED. The supplied log remains USER-REPORTED evidence; new diagnostics require the user-run build and device test.
- Source commits: 599c2d2a18b278117c5af88efb973d481c23a401, e49064982a653b061e517d25b11dd51581739f01.

- Follow-up source commit e6a7c70876ac1bcbef418c732ceb2933e2c3d4e5: corrected the non-optional dictionary access in the guarded check-in diagnostic path; source re-fetch confirms the final access form.

- Follow-up source commit 4df7258c0647c02a2aa1f2b24d53a3268ceee99b: split the optional DOM-payload guard from the unique-visible-element guard so the diagnostic dictionary is only read after it is safely unwrapped.


## 2026-12-15 — CP-23: Xác minh thiếu luồng chọn sản phẩm trong nhiệm vụ Product

- User-reported: nhiệm vụ “View any two deals” mở được trang nhiệm vụ nhưng Tool không tự chọn/mở sản phẩm để xem.
- VERIFIED in current source: missionKind classifies “view any” as product; supportsTimedVisitHandler allows product/video; after the task page opens, WebView .waitingForPage transitions directly to .scrolling; .scrolling only changes scrollTop of a generic scroll container and then returns to the mission list. There is no product-card candidate selection, product-detail navigation, per-product visit counter, or return-to-product-list loop.
- VERIFIED: productCards diagnostic currently captures only visible text snippets from broad class selectors; it does not capture clickable anchor hrefs, stable product identity, or product-detail evidence. It cannot safely drive selection.
- ROOT CAUSE: product is currently routed through a generic timed scroll handler, not a product-view handler. This directly explains why the tool enters the task but does not choose a product.
- BLOCKED for safe product-click implementation: no live DOM snapshot/screen recording from the task page is available to verify the actual Lazada product-card structure, anchor targets, navigation behavior, or success signal. Guessing selectors or tapping arbitrary product-looking elements risks opening ads/navigation or counting a non-product.
- Decision: do not add guessed selectors, coordinate taps, direct JS clicks, or false completion logic. Next implementation must be based on an on-device capture of the task page showing product cards and at least one opened product detail page. Then add a dedicated product-browse state machine: choose distinct visible product, HID tap, verify product-detail navigation, dwell, Back, verify return to task page, repeat until required count; count only verified product detail visits.
- Search tasks remain a separate unsupported flow; do not conflate Search + Product with Product-only.
- Protected: check-in, claim selector/OK confirmation, task state machine timeout/recovery, current progress/log UI, and generic scroll handler.
- Source changes: NONE (intentionally blocked pending DOM evidence). Build/runtime: NOT TESTED.


## 2026-12-21 — CP-24: Tiếp nhận video quy trình cào xu thủ công và audit toàn bộ handler

- User-provided primary evidence: GitHub issue comment https://github.com/Truongpink/Tpios/issues/1#issuecomment-7909242818; attachment URL https://github.com/user-attachments/assets/5ebdcc68-3ad2-4bd2-a3e0-4b75c4159dc4.
- VERIFIED: GitHub issue API confirms comment 7909242818 contains the video attachment URL. The preceding comment 7909220737 reports a failed upload; the linked comment itself has a valid attachment reference.
- BLOCKED: the GitHub connector returns the attachment URL but cannot fetch the binary media; web access to the attachment endpoint is also unavailable in this environment. Therefore the video contents, individual gestures, screens, timings and completion signals have NOT been observed. This checkpoint stores the original evidence reference, not a transcript of the video.
- ECC Shin v1.0 master instructions re-read. Applied Verify First–Act Second, evidence classification, minimal change and no false test claims.
- VERIFIED source audit in TPIOSCaoXu.swift: observer polls every 2 seconds; WebView observer captures page headings, interactive labels, mission titles and a text-only `productCards` diagnostic. That diagnostic does not provide product href/identity or detail-page verification.
- VERIFIED source audit: `missionKind` classifies search/game/video/notification/product/scroll/other. `supportsTimedVisitHandler` only admits scroll/product/video. Both WebView and native timed-visit paths transition to generic scrolling; they do not implement product selection or product-detail visit counting. Search/game/notification/other do not have dedicated task handlers.
- VERIFIED source audit: check-in uses unique-visible `#lazcoins-check-in-button` evidence before HID; mission selection uses visible mission cards/action controls; claim path scans for `.mission-item-btn-claim` and confirmation flow. These are source-level observations, not device runtime proof.
- USER-REPORTED (prior runtime logs): mission-card lookup failures, check-in selector absent in observed DOM, unsupported Search/Game/Notification/Other and repeated app resign-active messages.
- ROOT CAUSE confirmed for CP-23: Product tasks currently use generic timed-scroll, not product browsing. The exact Lazada UI sequence and selectors must be extracted from the actual video before implementing handlers.
- Decision: no source code changed in CP-24 because the core manual workflow video is not readable by the current tool. Do not infer task actions, selector names, coordinates, wait durations, or success conditions from the attachment URL alone.
- Required next evidence: upload the MP4 directly into this ChatGPT conversation as a video/file attachment so its frames can be inspected. Once available, transcribe the full manual sequence and compare every step against the current source before modifying handlers.
- Protected: check-in, mission claim selector and OK confirmation, current progress/log UI, state persistence, timeout/recovery and generic scroll behavior. No refactor or workflow changes.
- Build / GitHub Actions / install / runtime: NOT RUN.


## 2026-12-21 — CP-25: Đã trích xuất và xem video thủ công; thêm DOM evidence cho Product/Search/Store

- GitHub attachment đã tải thành công bằng công cụ tải user-content chuyên dụng: `5ebdcc68-3ad2-4bd2-a3e0-4b75c4159dc4.mp4`; 362.1 giây, 10 fps, 464×848. Không cần người dùng upload lại.
- Đã xem toàn bộ video theo các khung hình xuyên suốt và lưu quy trình quan sát vào `CAOXU_MANUAL_WORKFLOW.md`.
- VERIFIED từ video: “View any two deals” yêu cầu vào danh sách Coins Mission JFY, mở hai trang chi tiết sản phẩm khác nhau, quay lại giữa các lượt; tiến độ thể hiện 1/2 rồi 2/2. Search task mở kết quả với từ khóa đã điền và yêu cầu xem N trang chi tiết; video thể hiện 3/3. Store task mở LazCoins x Brands, vào ba gian hàng khác nhau và đạt 3/3. Các nhiệm vụ timed visit, LazMall, game, Check-in và notification cũng được ghi lại với mức độ xác minh riêng trong tài liệu.
- VERIFIED source root cause: Product đang generic timed-scroll; Search/Store không có handler riêng. Video xác nhận chuỗi thao tác và số lượt, nhưng không cung cấp DOM selectors/href/accessibility identifiers.
- Source CP-25: trả `missionActions` ra payload; thêm chẩn đoán `imageLinks` và `productCandidates` (text/href/class/image count/size); log một lần cho mỗi task/page có link ảnh. Đây chỉ là quan sát, KHÔNG tự chạm sản phẩm/gian hàng và không thay đổi state machine.
- Lý do chưa bật auto-click Product/Search/Store: chưa có bằng chứng DOM runtime về card link thật, detail-page marker và store identity. Không đoán selector/URL/tọa độ; bước tiếp theo dùng diagnostic log từ lần chạy thiết bị để triển khai handler có xác minh.
- Bảo vệ: check-in, claim `.mission-item-btn-claim`, OK confirmation, recovery, state persistence, progress/log, generic timed-scroll không bị thay đổi.
- Build / Actions / install / runtime: NOT RUN.


## 2026-12-22 — CP-26: Video-first audit và sửa chọn WebView khi Native quay lại

- Starting main: 748392ec1b188ed7bf8742e60e9fc61dbba09117.
- ECC: đã đọc lại ECC Shin Universal v1.0 master instructions; áp dụng Verify First–Act Second, evidence labels, minimal diff và báo cáo tách RESEARCHED / IMPLEMENTED / VERIFIED.
- Primary behavior spec: video GitHub comment 7909242818 và CAOXU_MANUAL_WORKFLOW.md. Không dùng log lỗi làm đặc tả hành vi.
- VERIFIED source gap: Product/Video/Scroll hiện cùng dùng generic timed-scroll; không có product detail loop. Search và Store không có handler. Video xác nhận yêu cầu hành vi nhưng không cung cấp selector/href/accessibility identity để chọn đúng card.
- IMPLEMENTED: native return recovery không còn đòi hỏi tổng số WKWebView trong cửa sổ phải bằng đúng một. Chọn theo thứ tự: WebView Lazada khớp URL danh sách đã xác nhận; WebView Lazada duy nhất có Back history; WebView Lazada duy nhất. Nếu không xác định duy nhất, vẫn bỏ qua an toàn.
- Source commit: 71844ca830e171614e5d568bf391327a112b8ce2.
- Internet research: Apple WKWebView navigation and goBack docs: https://developer.apple.com/documentation/webkit/wkwebview ; https://developer.apple.com/documentation/webkit/wkwebview/goback%28%29.
- NOT IMPLEMENTED: product selection/detail/repeat; Search → results → product views; three distinct store visits; dedicated game/notification/widget/DailyRewards/voucher flows. These need reliable target identification and completion evidence beyond what the video alone exposes.
- Protected: HID DOWN/UP, check-in, claim/OK, state persistence, observer cadence, task progress/log UI, popup recovery and generic timed-scroll.
- Build / Actions / install / device runtime: NOT RUN. User runs workflow and device validation.
- Next: implement dedicated task state machines only where the target can be identified and verified without guessed selectors; do not use generic scrolling as a substitute for Product/Search/Store.

## CP-27 — Manual DOM capture trước khi triển khai handler

- IMPLEMENTED trong TPIOSCaoXu.swift: chế độ ghi DOM thủ công tách khỏi automation; dừng observer timer; không gửi HID, click, scroll, điều hướng hoặc claim.
- Người dùng chọn loại màn hình/event rồi bấm capture. Mỗi snapshot có event ID, timestamp, session ID và JSON payload có giới hạn.
- DOM payload gồm mission cards, headings, interactive controls, product links, image references, content nodes (title/price/SKU/rating/review/sold), selector ancestry/children và search query được nhận diện.
- Privacy: strip query/hash khỏi URL; redact email/phone; không đọc storage/cookies/password/form values; không dump raw HTML hoặc body text; cap 40 event; không upload.
- Capture chỉ nhận một WKWebView Lazada hiển thị duy nhất; trường hợp không có hoặc nhiều ứng viên sẽ ghi capture error, không tự chọn.
- Build / Actions / install / device runtime: NOT TESTED. Cần người dùng tự build và test trên iPhone.
- Next: thu JSON snapshot cho từng màn hình trong video thủ công; đối chiếu selector/path/href thật trước khi thiết kế Product/Search/Store state machine. Không dùng log cũ làm thay thế.


## CP-28 — Sửa discovery màn hình khi ghi DOM thủ công

- VERIFIED từ source CP-27: capture chỉ quét một root nội dung được chọn từ cửa sổ `.normal` và loại mọi WKWebView không có URL host chứa `lazada`. Điều kiện host là nguyên nhân trực tiếp khiến WebView có host khác hoặc URL chưa sẵn sàng bị loại; JSON CP-27 không chứng minh màn hình là native.
- VERIFIED kiến trúc overlay: TPIOS tạo `TPIOSPassThroughWindow` ở `.alert + 1`; panel Cào Xu nằm trong cửa sổ overlay này. Discovery mới loại cửa sổ overlay của chính panel, không lấy nó làm nội dung Lazada.
- IMPLEMENTED: quét mọi cửa sổ foreground phù hợp nằm dưới overlay; tìm WKWebView hiển thị bất kể host; kiểm tra cả trạng thái ẩn/alpha của ancestor và diện tích thực sự nhìn thấy.
- IMPLEMENTED: chỉ chọn WebView duy nhất đủ lớn hoặc WebView chính có diện tích hiển thị vượt ứng viên kế tiếp ít nhất 1.5 lần và chiếm tối thiểu 25% cửa sổ. Nếu mơ hồ thì không chạy JavaScript và ghi candidate metadata.
- IMPLEMENTED: nếu không có WKWebView, JSON ghi số lượng view native, button/label/text field/search bar/scroll view và top class names; không thu nội dung text hoặc giá trị nhập liệu.
- Privacy: discovery chỉ ghi class, host/path, frame/diện tích, window metadata; URL an toàn loại query/hash; không đọc cookie/storage/password/form values; không upload.
- NOT TESTED: Swift compile, build, Actions, install và capture runtime trên iPhone. Không kết luận màn hình tìm kiếm thực tế là native hay WebView cho đến khi có JSON CP-28 từ thiết bị.
- Next: người dùng tự build, mở đúng màn hình tìm kiếm, chọn “Kết quả tìm kiếm”, bấm ghi DOM và gửi JSON. Chỉ sau đó mới xác định được loại view và selector thực tế.


## 2026-12-22 — CP-29: Fix compile errors from CP-28 DOM discovery

- Starting main: CP-28 commit 13584b9222be20383d5a6ee23771018492cfac22; failing build run #309 (run ID 50929863307).
- VERIFIED build log: Objective-C compilation succeeded. Swift compilation failed at TPIOSCaoXu.swift:2443 because the chained connectedScenes/window expression exceeded Swift type-checking limits, and at line 2887 because NSStringFromCGRect is unavailable in Swift 3+.
- IMPLEMENTED source commit: 71b97a42d45ae080b4e56a72a654e919342e4b65. Split scene/window discovery into explicitly typed intermediate values and a simple loop; replaced NSStringFromCGRect with NSCoder.string(for:); removed two unused local counters introduced in the native-view summary path.
- Workflow audit: build.yml correctly compiles Objective-C then Swift, packages and uploads the dylib only after successful compilation. backup-release.yml intentionally refuses to create a backup release without a successful build for the current or parent commit. No workflow YAML changes were necessary; the immediate failure was Swift source compilation.
- Build run #308 (ID 50929623751) was cancelled; run #309 failed on Swift compile. No workflow was rerun or dispatched by this repair.
- NOT TESTED: compilation after the fix, artifact upload, backup-release workflow, install and iPhone runtime. User must run the build workflow manually.


## 2026-12-22 — CP-30: Manual native UI hierarchy capture

- Starting source blob: `2a03dfcb5d2992a1fa7e30660cddd76c7c18164a` (CP-29 HEAD recorded in prior checkpoint).
- Implemented a native UIKit hierarchy snapshot fallback when manual capture finds no visible WKWebView. Existing WKWebView DOM capture remains unchanged; ambiguous WKWebView candidates still fail safely.
- Native capture chooses the largest foreground content window at or below `.normal`; if another eligible window is within 10% of its area, capture is refused as ambiguous.
- Snapshot is bounded to 180 nodes and depth 8; includes runtime class, frame/visible frame, visibility, alpha, safe UILabel/button/accessibility text, button enabled state, text-field/search placeholders, and scroll geometry. It never reads text-field/search values.
- Manual button only; no automation, taps, scrolling, navigation, claim, or server upload. Existing 40-record in-memory cap remains.
- NOT TESTED: Swift compile, Actions, install, and device runtime. Native hierarchy contents and product-card semantics must be confirmed from the next iPhone JSON; class names alone are not treated as product evidence.


## 2026-12-22 — CP-31: Repair CP-30 Swift compile failure

- VERIFIED: user-triggered build run #315 (`50973629889`) on CP-30 commit `5d912f0be805c679654b24d093408c4bc5ad7e31` failed in `Compile Swift sources`; Objective-C compile succeeded.
- Job log identified two fatal errors at `TPIOSCaoXu.swift:2913-2914`: `NSStringFromCGSize` and `NSStringFromCGPoint` are obsolete in Swift and must use `NSCoder.string(for:)` or a compatible representation.
- IMPLEMENTED: replace the two geometry formatters with simple numeric `width x height` and `x,y` strings; remove two unused local values from the same claim-scan no-claim branch (warning-only cleanup).
- Workflow YAML files were inspected and left unchanged. Packaging/upload were skipped because Swift compilation failed; backup workflow remains gated on successful build.
- NOT TESTED: compilation after repair, artifact upload, backup release and device runtime. No workflow was dispatched or rerun by this repair.


## 2026-12-22 — CP-32: macOS hosted runner queue delay

- VERIFIED: `.github/workflows/build.yml` uses one standard `macos-latest` job; no workflow-level/job-level concurrency group or matrix fan-out is configured. Workflow YAML was inspected and left unchanged.
- VERIFIED: run #316 (`50974201846`) was created at `04:41:23Z` and completed cancelled at `04:55:14Z` (13m51s elapsed); its build job was cancelled before normal build steps were exposed. Run #317 (`50976255968`) was still queued at the last API inspection (`04:55:21Z` creation). Earlier #313 completed in 5m52s and #307 in 39s, showing highly variable end-to-end time; run durations include queue and execution, so they are not pure runner-start measurements.
- VERIFIED externally: GitHub staff stated on Dec 13 that increased macOS usage and capacity peaks are causing longer Mac runner queues and some cancellations; additional Mac capacity was planned for Jan-Feb 2027. GitHub docs also explicitly warn macOS jobs may take longer during high demand. Public status page showed Actions operational on Dec 22; it does not expose per-label capacity.
- Assessment: strong evidence points to shared GitHub-hosted macOS ARM64 capacity pressure, not TPIOS Swift source or YAML. No account concurrency saturation is demonstrated by the available run sequence; account-wide usage could not be fully inspected.
- Decision: do not change `macos-latest`, Xcode selection, workflow structure, or source. Keep the compatible standard runner and avoid speculative label switching; `macos-15` is not a guaranteed workaround and could be capacity constrained too.
- NOT TESTED: live queue resolution of #317 after the last API snapshot. No workflow dispatch/rerun, build, release or install was performed by this investigation.


## 2026-12-22 — CP-33: Tối giản dữ liệu DOM capture

- Source commit: 09d793c1c967c28080bb377480eee6f5008bfc61.
- Native UIKit capture chỉ lưu tối đa 32 phần tử có chữ/nút/placeholder hữu ích, kèm loại phần tử và class tùy biến gần nhất để truy dấu thành phần; bỏ toàn bộ cây view, wrapper UIKit, frame, alpha, depth, số liệu scroll và thống kê cửa sổ.
- WebView capture chỉ lấy nhóm dữ liệu theo loại màn hình đã chọn; giới hạn số nhiệm vụ/sản phẩm/nội dung/nút, không ghi cây con, ảnh riêng lẻ, toàn bộ counts hoặc giá trị ô tìm kiếm.
- JSON giữ một session_id ở cấp sự kiện cùng event_id, captured_at, screen_type và dữ liệu cần thiết. Lỗi chỉ ghi thông báo ngắn, không đính kèm discovery dump.
- Bảo vệ dữ liệu nhập: không đọc UITextField.text, UISearchBar.text hoặc input.value; URL bỏ query/hash; email/điện thoại được che.
- Không thay đổi automation, task handlers, tap/scroll/navigation/claim. Không chạy Actions/build/install/device test; user tự chạy workflow.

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

### User direction
Pivot away from DOM-based task inference. Record only actual user touch actions and the directly touched target information available from iOS. Option B: identify the target object when the runtime exposes it; otherwise retain coordinates and gesture data only. No unrelated page data, DOM dumps, screenshots, or broad view-hierarchy snapshots.

### Verified source findings
- `ARCHITECTURE.md` documents TPIOS as an injected iOS dynamic library; `TPIOSBootstrap.m` schedules startup in the host process.
- `CHMTouchBackend.h/.m` currently exposes only synthetic touch dispatch with DOWN and UP phases. It creates HID events and calls `UIApplication.sendEvent` to deliver those synthetic events; it does not subscribe to physical digitizer input or retain a recording.
- `TPIOSCaoXu.swift` currently collects `manualTargetTaps` from a WebView DOM listener. That is DOM click instrumentation, not a physical UIKit touch recorder.
- `TPIOSAutoClickPanel.swift` has a coordinate picker and HID replay scheduler, not a physical touch recorder.
- `.github/workflows/build.yml` compiles `*.swift`, so a Swift recorder module would be included without adding a new Objective-C source to the compile list.

### Architecture decision
Classification: **B — CONDITIONAL**. A recorder can be implemented by observing `UIApplication.sendEvent` inside the injected host-app process. It must filter TPIOS overlay touches and suppress events generated by TPIOS HID replay. Record only the active touch sequence: normalized start/end coordinates, gesture classification, elapsed time/interval, and a minimal target descriptor (view class plus accessibility identifier/label or control title only when directly available). Do not traverse the view hierarchy or inspect DOM.

Target identity is conditional: UIKit may expose only a WebView/content-host view for Lazada web content. In that case, store the available view descriptor and coordinates; do not infer the specific DOM button/product.

### Replay boundary
The current HID backend supports DOWN/UP only. Tap and hold replay may be possible using those phases; swipe replay requires a separately verified MOVE phase and is not included in this checkpoint. Do not implement replay until physical recording has been built and verified on device. No claim/purchase/payment/permission action should be replayed automatically.

### CP-35 outcome
Research complete; no source code changed in this checkpoint. The next implementation checkpoint is a minimal recorder with explicit Start/Stop and one-record export, then user device verification. Multi-touch, replay, swipe injection, and DOM target identification remain out of scope until evidence supports them.


## CP-36 — Touch Recorder: dừng triển khai vì chưa chứng minh được cách cô lập an toàn

- Ngày: 2026-12-22.
- Starting main: `33570b2915d52c194702f71fa2d6dc3a2d738d08` (được kiểm tra lại trước phiên này; các file nguồn bên dưới được đọc trực tiếp từ `main`).
- Phạm vi: đánh giá triển khai Touch Recorder độc lập; ưu tiên tuyệt đối không tác động luồng Cào xu đang ổn định.
- ECC: đã đọc `ECC-SHIN-UNIVERSAL-COMPLETE/ECC-SHIN-UNIVERSAL-v1.0/ECC-UNIVERSAL-MASTER-INSTRUCTIONS.md`.
- VERIFIED: `CHMTouchBackend.m` tạo `UIEvent`/`UITouch` tổng hợp và gọi `[application sendEvent:touchEvent]`; backend cũng enqueue/dispatch HID event với sender ID riêng. Đây là đường gửi chạm giả lập hiện hữu, không phải recorder chạm thật.
- VERIFIED: `TPIOSController.swift` quản lý overlay bằng `TPIOSPassThroughWindow`; loại trừ cửa sổ overlay không đồng nghĩa có thể phân biệt mọi chạm vật lý với chạm HID tổng hợp ở cấp `UIApplication`.
- Kết luận: để thu chạm thật trên nội dung Lazada, phương án khả thi ở cấp kiến trúc phải quan sát luồng sự kiện UIKit dùng chung (ví dụ `UIApplication.sendEvent`). Chưa có bằng chứng source/runtime đủ để bảo đảm hook này không xung đột hook khác, không ghi nhận nhầm HID tổng hợp, và luôn chuyển tiếp event gốc chính xác một lần. Cài hook chỉ khi Start rồi tháo khi Stop cũng chưa được chứng minh an toàn.
- Quyết định: **STOP — không thêm recorder, không swizzle/hook `sendEvent`, không sửa bootstrap, backend, controller, WebView hay `TPIOSCaoXu.swift`.** Không thay recorder toàn app bằng recorder chỉ chạm overlay vì cách đó không ghi được thao tác chạm trên Lazada và sẽ sai mục tiêu.
- Source changes: NONE. Cào xu, claim, observer, DOM, WebView, mission detection và cấu hình được giữ nguyên.
- Build/Actions/install/device: NOT RUN.
- Trạng thái: RESEARCHED; IMPLEMENTED = NO; VERIFIED runtime = NO.
- Điều kiện mở lại: cần một cơ chế quan sát chạm thật có hợp đồng chuyển tiếp event rõ ràng, nhận diện HID tổng hợp đáng tin cậy, kiểm soát vòng đời không xung đột và bằng chứng test độc lập trước khi tích hợp. Nếu không có, giữ nguyên quyết định dừng.


## CP-37 — Dùng CHMTouchBackend làm bộ phát lại, không nhầm với bộ ghi (2026-12-22)

### Kết quả kiểm tra
- `CHMTouchBackend.h/.m`: chỉ có API phát tọa độ với phase DOWN/UP; tạo `UITouch`/`UIEvent` tổng hợp và gửi vào UIKit/HID. Không có API đăng ký, nhận hoặc lưu chạm vật lý từ digitizer.
- `TPIOSTapTest.swift`: `TPIOSAutoClickEngine.dispatchTouch` gọi `TPIOSCHMTouchDispatch`; đây là wrapper phát chạm, không phải recorder.
- `TPIOSCaoXu.swift`: `manualTargetTaps` được lấy từ JavaScript click listener của WebView. Nó chỉ là dữ liệu DOM click có chọn lọc, không thể thay cho chuỗi chạm tay UIKit.
- Repo có nhiều method-swizzling hook độc lập; chưa có hook `UIApplication.sendEvent` recorder. Thêm hook mới mà chưa có test chứng minh event gốc được chuyển tiếp đúng một lần và synthetic HID bị loại đáng tin cậy là không phù hợp với yêu cầu giữ ổn định Cào xu.

### Quyết định kiến trúc
- Dùng `CHMTouchBackend` làm **replay sink** tiềm năng cho thao tác DOWN/UP đã ghi, không dùng nó làm nguồn ghi.
- Tap/hold có thể được đánh giá ở checkpoint sau khi đã có bản ghi vật lý hợp lệ.
- Swipe chưa hỗ trợ vì backend không có MOVE phase.
- Không triển khai recorder bằng DOM listener hoặc overlay-only vì không đáp ứng yêu cầu ghi thao tác tay trên Lazada.

### CP-37 outcome
- STOP trước source implementation do chưa chứng minh được nguồn nhận chạm vật lý độc lập, bộ lọc chạm HID giả và bảo toàn event pipeline.
- Không sửa source; không thay đổi chức năng Cào xu, menu, WebView, bootstrap, controller hoặc backend.
- Build/Actions/release/install/device: NOT RUN.
- Trạng thái: RESEARCHED; Touch Recorder NOT IMPLEMENTED; replay-sink reuse CONDITIONALLY FEASIBLE; runtime NOT TESTED.
- Điều kiện mở lại: có thiết kế observer cô lập và bằng chứng test vật lý trên iPhone trước khi phát triển replay.
