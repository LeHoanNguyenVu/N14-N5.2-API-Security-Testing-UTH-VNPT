# M02 Deliverables — SEC-01 đến SEC-03 (OWASP crAPI)

Phạm vi đợt commit này bao gồm các tài liệu đã chốt từ **SEC-01** đến **SEC-03** (Phạm Đức Minh — vai trò M02). 

## Cấu trúc thư mục

- **`SEC-01/`**
  - `N5.2_M02_SEC-01_API_Inventory_v1.0.xlsx` — Danh mục 31 API Endpoints & 20 Test Case `TC-SEC` (bản chốt hiện tại).
  - `scripts/` *(tùy chọn)* — `verify_api_inventory_v2.py` và `run_crapi_sec01_tests_v2.py` (đã có cơ chế masking `<REDACTED_JWT>`; lưu ý trong mã `run_crapi_sec01_tests_v2.py` vẫn tham chiếu tên xuất cũ là `SEC-01_Security_Test_Cases.xlsx`).
- **`SEC-02/`**
  - `N5.2_M02_SEC-02_Architecture_DataFlow_Report_v1.0.docx` — Báo cáo phân tích Role, Data Flow & luồng nghiệp vụ.
  - `N5.2_M02_SEC-02_Role_Permission_Matrix_v1.0.xlsx` — Ma trận vai trò/quyền hạn (31 API) & ma trận CRUD.
  - `N5.2_M02_SEC-02_DFD_Level1_Trust_Boundaries_v1.0.xml` — Sơ đồ draw.io DFD Level 1 & 5 Trust Boundaries.
  - `N5.2_M02_SEC-02_ERD_Data_Linkage_v1.0.xml` — Sơ đồ draw.io ERD & liên kết dữ liệu liên dịch vụ.
- **`SEC-03/`**
  - `N5.2_M02_SEC-03_Threat_Model_Security_Analysis_v1.1.docx` — Báo cáo phân tích mối đe dọa STRIDE & OWASP API Top 10 (2023).
  - `N5.2_M02_SEC-03_Threat_Model_Risk_Register_v1.2.xlsx` — Bảng Risk Register bản chốt mới nhất (19 rủi ro, truy vết 42 SecTC / 31 API). 

## Còn thiếu
- Bảng `SEC-01_SEC-04_ID_Mapping_Template` và đầu ra `SEC-04` / Finding Register (`N14-30`): đang chờ phản hồi mapping/test case từ M03 và M04.