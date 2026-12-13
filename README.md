# Hệ thống Kiểm kê kho bằng Quét mã vạch tích hợp Chatbot AI (QL17-M)

## Thành viên thực hiện (Nhóm CLAUDE)
- Phạm Đăng Khoa
- Nguyễn Quang Huy
- Nguyễn Hải Đăng

## Cấu trúc thư mục
- `mobile_app/`: Ứng dụng di động Flutter (`UnitSwap` v1.0.0 — nền tảng cho ứng dụng kiểm kê Android)
- `web_admin/`: Trang web quản trị, đối chiếu và duyệt chênh lệch
- `backend/`: Back-end REST API & Cơ sở dữ liệu
- `docs/`: Tài liệu phân tích, thiết kế (ERD, Figma, Swagger, SOP)

## Quy trình Git (Gitflow)
- `master`: Bản phát hành chính thức (`v0.1`, `v0.2`, `v1.0`)
- `develop`: Nhánh tích hợp phát triển chính
- `feature/*`: Tách từ `develop`, merge về `develop` qua Pull Request
- `release/*`: Tách từ `develop` khi đóng gói phiên bản, merge vào `master` và `develop`
- `hotfix/*`: Tách từ `master` khi vá lỗi khẩn cấp, merge vào `master` và `develop`

## Chạy và kiểm thử nhanh (`mobile_app`)
```bash
cd mobile_app
flutter pub get
flutter analyze
flutter test
flutter run
```
Xem chi tiết kiến trúc, đa ngôn ngữ (l10n) và cấu hình ký release Android tại [mobile_app/README.md](mobile_app/README.md).
