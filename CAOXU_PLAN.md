

## CP-14 — 2026-12-08: Ưu tiên URL danh sách nhiệm vụ đã xác nhận

- Source commit: `2e3ba6e460d6059a784f1a18d692c4be42c9f5d9`.
- Nguyên nhân từ source/log: khi `.lazcoins-check-in-date` tồn tại duy nhất, luồng mở danh sách vẫn gửi HID theo tọa độ DOM; URL danh sách đã được xác nhận chỉ được dùng khi không tìm thấy control. Log runtime cho thấy hit-test nhận `WKChildScrollView`, không chứng minh đã chạm đúng nút.
- IMPLEMENTED: ưu tiên điều hướng trực tiếp đến `missionsPageURL` đã lưu từ trang có `.mission-item-center`; chỉ dùng click DOM khi chưa có URL hợp lệ; bỏ HID tọa độ cố định khỏi luồng mở danh sách.
- IMPLEMENTED: vẫn chờ observer xác nhận `.mission-item-center`; lần mở thất bại được retry có giới hạn, không coi việc gọi điều hướng/click là thành công.
- NOT TESTED: Swift build, GitHub Actions và runtime trên iPhone/Lazada.
- Giữ nguyên luồng Điểm danh, claim xu, xử lý thẻ và scroll nhiệm vụ.
