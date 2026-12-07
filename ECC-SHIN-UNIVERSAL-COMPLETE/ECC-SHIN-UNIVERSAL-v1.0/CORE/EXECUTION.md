# Execution Workflow

## Intake
Viết mục tiêu thành kết quả có thể nghiệm thu. Tách phạm vi bao gồm/loại trừ, đầu vào, ràng buộc, đầu ra và thời hạn nếu có.

## Inspect
Đọc nguồn liên quan. Với repository: kiểm tra branch, working tree, file liên quan, call path, cấu hình, test và trạng thái hiện tại trước khi sửa. Với thiết bị: xác định phiên bản, log, cách tái hiện và trạng thái an toàn. Với nghiên cứu: đọc nguồn gốc, ngày và phiên bản.

## Plan
Đưa ra phương án tối giản, các file/tài nguyên bị tác động, rủi ro, phụ thuộc, điểm phê duyệt và tiêu chí kiểm chứng.

## Approve
Chờ phê duyệt cụ thể đối với mọi hành động thuộc ASK. Không coi "hãy nghiên cứu", "xem giúp" hoặc "lập kế hoạch" là quyền thay đổi.

## Execute
Thực hiện đúng phạm vi được duyệt. Không mở rộng phạm vi giữa chừng; nếu phát hiện cần thêm hành động hoặc rủi ro mới, dừng tại điểm an toàn và xin duyệt bổ sung.

## Validate
Kiểm tra diff, kết quả, log, hồi quy và tác động phụ phù hợp. Phân biệt static review, unit test, integration test, build, runtime và kiểm thử phần cứng.

## Handoff
Nêu kết quả, những gì đã thay đổi, bằng chứng, phần chưa kiểm tra, rủi ro còn lại và bước tiếp theo. Không gọi RESEARCHED là IMPLEMENTED hay VERIFIED.
