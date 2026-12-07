# Nhóm N14 – Đề tài N5.2: Kiểm thử bảo mật API giữa ứng dụng di động và hệ thống Backend

Kho lưu trữ tập trung hồ sơ, tài liệu kiểm thử, bộ Postman/Automation và mã nguồn thuộc **Học kỳ Doanh nghiệp UTH – VNPT NET** (01/11/2026 – 06/03/2027).

## 1. Phạm vi & Lộ trình
- **Luồng 1 (19/11 – 19/12/2026):** Triển khai lab OWASP crAPI local bằng Docker, khảo sát API Inventory, thiết kế & thực thi kiểm thử bảo mật (Authentication, Authorization, Input & Configuration), chạy OWASP ZAP và tổng hợp Findings.
- **Luồng 2 (03/01 – 27/02/2027):** Phát triển Backend riêng (Spring Boot + MySQL — triển khai sau khi `GOV-06` được phê duyệt), kiểm thử bảo mật, remediation, tích hợp Newman/Jenkins CI/CD và bàn giao cuối kỳ.

## 2. Phân công thành viên (Nhóm N14)
| Mã | Thành viên | Vai trò / Workstream | Thư mục làm việc chính |
| :--- | :--- | :--- | :--- |
| TL | Thúc Toàn | Team Leader – Governance & Reporting | `00_Governance_and_Reports/` |
| M01 | Phạm Tuấn | Backend Developer / Lab Engineer | `01_Lab_Setup/`, `02_Backend_Source/` |
| M02 | Đức Minh | Security Analyst / API & DB Designer | `02_Security_Analysis/`, `01_Architecture_and_ERD/` |
| M03 | Ngô Châu Huy | Security Tester – Authentication | `.../Authentication/` |
| M04 | Phạm Trần Gia Hùng | Security Tester – Authorization | `.../Authorization/` |
| M05 | Giang Thị Ngọc Hân | Security Tester – Input & Configuration | `.../Input_Configuration/` |
| M06 | Nguyên Vũ | QA Engineer / Automation & GitHub Admin | `01_Lab_Setup/`, `Templates/`, `04_Postman_Collection/`, `05_ZAP_Scanning/`, `04_QA_Automation_CICD/` |

## 3. Quy ước làm việc bắt buộc
1. **Không commit trực tiếp lên `main`:** Tạo nhánh mới theo cú pháp `<loai>/<ma-task>-<mo-ta>` (ví dụ: `docs/auth-01-testcases`, `feat/qa-02-postman`) rồi mở Pull Request.
2. **Commit message gắn Task ID:** `<type>(<Task-ID>): <mô tả ngắn>` (ví dụ: `docs(SEC-01): add crAPI 31 endpoints inventory`).
3. **Quy tắc đặt tên tài liệu:** `N5.2_<MaMem>_<TaskID>_<TenTaiLieu>_v<x.y>.<ext>` (không dấu, không khoảng trắng).
4. **Nguyên tắc bảo mật N5.2:** Tuyệt đối không đưa mật khẩu thật, JWT/token thật, credential, khóa riêng hoặc thông tin nội bộ chưa được duyệt lên repository; mọi ảnh bằng chứng phải được che mờ (mask) trước khi đẩy lên.