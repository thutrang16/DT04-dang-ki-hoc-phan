# DT04-đăng kí học phần

Đồ án cơ sở dữ liệu UTT • Hệ thống đăng ký học phần trực tuyến.

Java 21 · Spring Boot 3.4.5 · Spring Data JPA/Hibernate · Flyway · SQL Server 2022 Developer · T-SQL · Maven 3.9 · Docker Compose v2.

## Khởi chạy trên Windows

Cài Docker Desktop với Linux containers và PowerShell. Sau khi chấp nhận điều khoản SQL Server Developer cho môi trường học tập, mở PowerShell tại thư mục kho. Chạy dòng đầu một lần để tạo mật khẩu ngẫu nhiên cục bộ. Giữ nguyên .env khi dùng lại volume.

~~~powershell
.\setup.ps1
docker compose up --build -d
docker compose logs init app
docker compose ps -a
docker compose stop
~~~

Dòng cuối dừng hệ thống khi dùng xong. Máy chủ dùng localhost,14333. init tạo DT04 và tài khoản migration riêng. app chạy Flyway V1–V3 và validate rồi thoát. Kiểm tra mã thoát 0 của init và app, 17 bảng trong dt04 và 3 vai trò. Không đưa .env hoặc bản sao dữ liệu lên Git. Chưa có giao diện, API hay thủ tục đăng ký.

## Tổ chức kho

- docs/erd, docs/reports, docs/slides lưu bản vẽ, báo cáo và slide.
- database/bootstrap chỉ dùng trong Docker. database/migrations chứa DDL. database/seed có V3 nạp vai trò và preview.sql chỉ sinh kết quả xem thử.
- database/queries.sql chứa truy vấn nghiệp vụ. programmability, security, performance và backup ghi các việc cho mốc tiếp theo.
- app chứa mã Java và JUnit. Chạy mvn -f app/pom.xml test với JDK 21. Trong SSMS chọn DT04, chạy tests/catalog.sql và tests/erd_review.sql. Xem tests/concurrency cho kịch bản tải.
- Xem CONTRIBUTING.md để cập nhật phân công và gửi pull request.

## Nguồn và phạm vi

DDL chuyển từ 01_TaoCSDL.sql của nhóm sang schema dt04, bỏ lệnh tạo database khỏi Flyway. ERD do nhóm cung cấp. Khung Spring Boot kế thừa dự án cục bộ DT04 và DACSDL. Codex hỗ trợ tổ chức kho, cấu hình, tài liệu và kiểm thử. Cần đối chiếu trạng thái học kỳ UPCOMING với M1 trước khi duyệt DDL. Không sửa phiên bản đã áp dụng.
