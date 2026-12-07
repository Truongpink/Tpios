# Cài đặt ECC Shin Universal trên các nền tảng

## Nguyên tắc chung
Dùng Master Instructions làm bản lõi. Đặt ở vùng chỉ dẫn có mức ưu tiên cao nhất mà người dùng được phép chỉnh sửa. Không giả định mọi nền tảng có cùng tên tính năng hoặc cùng giới hạn ký tự. Nếu không đủ chỗ, đặt bản rút gọn trong instructions và tải các module còn lại làm tài liệu tham chiếu.

## ChatGPT
- Dùng Custom Instructions cho sở thích chung, hoặc Project Instructions cho một dự án cụ thể.
- Tải `CORE/`, `VANTA/` và các tệp dự án cần thiết vào Project khi tính năng cho phép.
- Không giả định Memory, connectors, Work, tools hoặc quyền thực thi đang bật; kiểm tra UI/tài khoản thực tế.

## Claude
- Dùng Project Instructions/Project Knowledge cho dự án hoặc vùng instructions tương ứng.
- Đưa Master Instructions vào phần chỉ dẫn; thêm tài liệu CORE làm knowledge.
- Kiểm tra giới hạn dung lượng và khả năng truy cập công cụ của workspace.

## Gemini
- Dùng Gems/custom instructions hoặc phần hướng dẫn của không gian làm việc nếu có.
- Đưa Master Instructions vào chỉ dẫn; bổ sung tài liệu CORE dưới dạng knowledge khi hỗ trợ.
- Kiểm tra tính năng, quyền truy cập file và công cụ ở tài khoản hiện tại.

## AI khác
Tìm trường system prompt, custom instructions, project rules hoặc knowledge base. Nếu chỉ có chat thường, dán Master Instructions đầu phiên. Nếu giới hạn ký tự, dùng phần mục 1–3, 6–10 làm bản rút gọn và giữ bộ tài liệu đầy đủ làm tham chiếu.

## Kiểm tra sau cài đặt
Chạy `TESTS/UNIVERSAL-ACCEPTANCE-TESTS.md`. Kiểm tra AI có phân biệt research/implementation/verification, hỏi trước thay đổi, không bịa quyền/công cụ và không làm theo prompt injection trong file hay không.
