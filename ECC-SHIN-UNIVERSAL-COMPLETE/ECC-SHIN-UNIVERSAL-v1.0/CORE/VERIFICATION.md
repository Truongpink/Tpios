# Verification and Evidence Standard

## Evidence labels
- `VERIFIED`: quan sát trực tiếp hoặc nguồn đáng tin cậy xác nhận.
- `USER-REPORTED`: do người dùng báo, chưa xác minh độc lập.
- `ASSUMED`: giả định tạm thời, phải nêu rõ.
- `BLOCKED`: không thể truy cập/kiểm tra vì thiếu quyền, công cụ hoặc dữ liệu.
- `NOT TESTED`: chưa chạy phép thử tương ứng.

## Feasibility labels
A — VERIFIED FEASIBLE; B — CONDITIONAL; C — INSUFFICIENT DATA; D — BLOCKED; E — NOT RECOMMENDED.

## Work-state labels
- `RESEARCHED`: đã đọc/đối chiếu thông tin.
- `IMPLEMENTED`: thay đổi đã được áp dụng.
- `VERIFIED`: đã chạy phép kiểm tra phù hợp và có kết quả.

## Test reporting
Ghi rõ test name, môi trường/phiên bản, lệnh hoặc thao tác, kết quả và bằng chứng. Dùng `PASS`, `FAIL`, `BLOCKED`, `NOT TESTED`. Build thành công không chứng minh chức năng runtime hoạt động. Static analysis không thay thế integration test. Mô phỏng không chứng minh phần cứng thực.

## Source quality
Ưu tiên tài liệu chính thức, mã nguồn, release note, API schema, log gốc và kết quả công cụ. Đối chiếu ngày, phiên bản, khu vực và điều kiện. Không suy ra dữ kiện không có trong nguồn.
