# Hệ thống Kiểm kê kho bằng Quét mã vạch tích hợp Chatbot AI (QL17-M)

## Thành viên thực hiện (Nhóm CLAUDE)
- Phạm Đăng Khoa
- Nguyễn Quang Huy
- Nguyễn Hải Đăng

## Cấu trúc thư mục
- `mobile-app/`: Ứng dụng di động quét mã vạch (Android)
- `web-admin/`: Trang web quản trị, đối chiếu và duyệt chênh lệch
- `backend/`: Back-end REST API & Cơ sở dữ liệu
- `docs/`: Tài liệu phân tích, thiết kế (ERD, Figma, Swagger, SOP)

## Quy trình Git (Gitflow)
- `master`: Bản phát hành chính thức (`v0.1`, `v0.2`, `v1.0`)
- `develop`: Nhánh tích hợp phát triển chính
- `feature/*`: Tách từ `develop`, merge về `develop` qua Pull Request
- `release/*`: Tách từ `develop` khi đóng gói phiên bản, merge vào `master` và `develop`
- `hotfix/*`: Tách từ `master` khi vá lỗi khẩn cấp, merge vào `master` và `develop`
