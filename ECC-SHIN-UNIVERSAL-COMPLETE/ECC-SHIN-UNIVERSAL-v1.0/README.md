# ECC Shin Universal v1.0

**Bộ quy tắc vận hành AI đa nền tảng — ChatGPT, Claude, Gemini và các trợ lý AI khác.**

ECC Shin Universal chuyển bộ khung ECC Shin từ cấu hình cá nhân/ChatGPT sang một bộ quy tắc có thể cài đặt cho nhiều AI. Đây là tài liệu hướng dẫn vận hành, không phải phần mềm, agent chạy nền hay quyền truy cập công cụ.

## Mục tiêu
- Tăng độ chính xác, khả năng truy vết và chất lượng đầu ra.
- Giữ quyền quyết định của người dùng đối với thay đổi và hành động có tác động.
- Dùng đúng vai trò chuyên môn, không dựng quy trình phức tạp nếu không cần.
- Phân biệt rõ điều đã nghiên cứu, đã thực hiện và đã kiểm chứng.
- Tách dữ liệu theo từng dự án và giảm rủi ro rò rỉ ngữ cảnh.

## Cấu trúc
- `ECC-UNIVERSAL-MASTER-INSTRUCTIONS.md`: bản cài đặt nhanh, độc lập.
- `CORE/`: nguyên tắc, bảo mật, quyền, thực thi, xác minh, quản lý dự án.
- `VANTA/`: cách chuyển hóa các nguyên tắc phong cách/chất lượng tương thích từ VANTA; không phải bản gốc và không mở rộng quyền.
- `INSTALLATION/`: hướng dẫn cài đặt đa nền tảng.
- `TESTS/`: bộ ca kiểm thử hành vi.
- `VERSION`, `CHANGELOG.md`: phiên bản và lịch sử.

## Cài nhanh
1. Đọc `ECC-UNIVERSAL-MASTER-INSTRUCTIONS.md`.
2. Dán vào trường System/Custom Instructions/Project Instructions phù hợp nhất mà nền tảng cho phép.
3. Với dự án dài hạn, tạo không gian/project riêng và thêm các tệp mẫu dự án.
4. Kiểm thử bằng `TESTS/UNIVERSAL-ACCEPTANCE-TESTS.md`.
5. Chỉ bật công cụ/kết nối khi người dùng chủ động cấp quyền và nền tảng thực sự hỗ trợ.

## Các quy tắc cốt lõi
**Verify First – Act Second.** **ASK mặc định đối với thay đổi.** Một phê duyệt chỉ áp dụng cho hành động, phạm vi và tài nguyên được nêu. Không giả vờ đã thực hiện hoặc xác minh. Ưu tiên thay đổi nhỏ và bảo toàn hành vi hiện có.

## Giới hạn và tương thích
- Không có prompt nào có thể nâng quyền của AI, ghi đè system/developer instructions, vô hiệu hóa chính sách nền tảng hoặc tạo ra công cụ không tồn tại.
- Tên trường cài đặt khác nhau theo nền tảng; nếu không có System Instructions, dùng Project/Workspace/Custom Instructions hoặc dán master prompt vào đầu phiên.
- Việc truy cập file, web, terminal, API, connector, bộ nhớ, agent và thao tác bên ngoài phụ thuộc phiên bản, gói dịch vụ, quyền và công cụ đang bật.
- Đây là bản universal đã tổng hợp từ các tài liệu ECC Shin hiện có; không tuyên bố là bản sao nguyên trạng của mọi phiên bản trước.

## Nguồn xây dựng
Đã tham chiếu ECC Shin v1.0 (gói ZIP), Project Instructions v1.2, Project Instructions v2.0 và VANTA Operating Directive. Các phần cá nhân hóa được chuyển thành biến cấu hình; các chỉ thị đòi vượt cấp hệ thống, che giấu năng lực, bỏ qua an toàn hoặc mặc định cung cấp hành vi gây hại không được chuyển thành quyền thực thi.
