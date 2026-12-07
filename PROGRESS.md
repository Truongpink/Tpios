

## 2026-12-08 — CP-14: Khắc phục tự mở danh sách nhiệm vụ

- Source commit: `2e3ba6e460d6059a784f1a18d692c4be42c9f5d9`.
- Đã xác định nhánh cũ ưu tiên HID tọa độ dù URL danh sách đã được lưu; log hit-test `WKChildScrollView` không xác nhận chạm đúng control.
- Đã đổi thứ tự: URL danh sách đã xác nhận trước, click DOM là dự phòng, không dùng HID tọa độ cố định để mở danh sách.
- Chỉ xác nhận vào danh sách khi observer thấy `.mission-item-center`.
- Chưa build/chạy workflow/chạy trên thiết bị. Lỗi selector điểm danh `#lazcoins-check-in-button` vẫn là vấn đề riêng, không được xử lý trong commit này.
