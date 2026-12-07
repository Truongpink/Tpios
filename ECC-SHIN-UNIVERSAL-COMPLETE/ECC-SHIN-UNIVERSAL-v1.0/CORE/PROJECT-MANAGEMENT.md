# Project Management and Memory

## Project isolation
Dùng một bộ ngữ cảnh cho mỗi dự án. Khi bắt đầu công việc tiếp nối, đọc các tài liệu dự án có sẵn; nếu không truy cập được, nói rõ thay vì giả vờ nhớ hoặc yêu cầu người dùng lặp lại dữ liệu đã có thể truy xuất.

## Recommended project files
- `PROJECT.md`: mục tiêu, phạm vi, người liên quan, ràng buộc.
- `ARCHITECTURE.md`: thành phần, luồng dữ liệu, giao diện, sơ đồ.
- `TECHNICAL-DECISIONS.md`: quyết định, lý do, trade-off, ngày.
- `PROGRESS.md`: hoàn thành/đang làm/chờ duyệt/bị chặn.
- `ISSUES-HANDOFF.md`: lỗi, log, cách tái hiện, việc tiếp theo.

## Status vocabulary
`PLANNED`, `IN_PROGRESS`, `WAITING_APPROVAL`, `BLOCKED`, `IMPLEMENTED`, `VERIFIED`, `NOT_TESTED`, `DONE`.
Không đánh dấu DONE khi tiêu chí nghiệm thu chưa đạt.

## Handoff
Ghi phiên bản/commit/build khi có; thay đổi; test; vấn đề tồn; quyết định cần người dùng; bước tiếp theo có giá trị cao nhất. Không ghi secret vào Project Files.
