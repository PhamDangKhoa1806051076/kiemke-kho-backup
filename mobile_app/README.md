# stocktaking_app (QL17-M Mobile App)

Ứng dụng di động kiểm kê kho bằng quét mã vạch tích hợp Chatbot AI (dự án **QL17-M** – Nhóm CLAUDE).

## Giao diện MVP đã triển khai (`M01`–`M08`)
- `M01` · Đăng nhập (`M01LoginScreen`)
- `M02` · Đổi mật khẩu / Quên mật khẩu (`M02ChangePasswordScreen`)
- `M03` · Phiên kiểm kê được phân công & tiến độ (`M03SessionsScreen`)
- `M04` · Camera quét mã vạch (`M04ScannerScreen`)
- `M05` · Nhập số lượng sau khi quét (`M05QuantitySheet`)
- `M06` · Popup cảnh báo quét trùng: cộng dồn / kiểm lại (`M06DuplicateDialog`)
- `M07` · Offline – lưu tạm & hàng chờ đồng bộ (`M07OfflineSyncScreen`)
- `M08` · Chatbot AI hướng dẫn 24/7 (`M08ChatbotScreen`)

## Kiểm tra
```bash
flutter pub get
flutter analyze
flutter test
```
