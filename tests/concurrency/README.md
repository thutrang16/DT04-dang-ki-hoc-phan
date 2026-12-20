# Kiểm thử đồng thời UC05

Khi có API đăng ký, chuẩn bị 50 sinh viên thử đủ điều kiện và lớp còn 1 chỗ (49/50). Gửi 50 yêu cầu đồng thời bằng k6, mỗi người một yêu cầu. Cần đúng 1 lượt thành công, 49 SECTION_FULL và sĩ số 50. Chạy tests/erd_review.sql để đối soát. Lưu thời gian, mã commit, tổng phản hồi và chênh lệch sĩ số. Chưa chạy.
